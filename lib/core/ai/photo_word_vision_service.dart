import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../config/env_config.dart';

class PhotoWordCandidate {
  const PhotoWordCandidate({required this.word, required this.meaningZh});

  final String word;
  final String meaningZh;
}

class PhotoRecognitionResult {
  const PhotoRecognitionResult({
    required this.primary,
    required this.candidates,
  });

  /// 主识别词（1 个）
  final PhotoWordCandidate primary;

  /// 备选词（最多 3 个，与主词去重）
  final List<PhotoWordCandidate> candidates;

  List<PhotoWordCandidate> get allOptions => [primary, ...candidates];
}

enum PhotoRecognitionErrorKind {
  missingKey,
  invalidKey,
  unsupportedModel,
  network,
  unrecognized,
  unknown,
}

class PhotoRecognitionException implements Exception {
  const PhotoRecognitionException({
    required this.kind,
    required this.userMessage,
    this.technicalDetail,
  });

  final PhotoRecognitionErrorKind kind;
  final String userMessage;
  final String? technicalDetail;

  @override
  String toString() => userMessage;
}

/// 简化版拍照识词 AI 视觉客户端：
/// 复用用户在本机「我的 → 设置 → AI」配置的 Key / Base URL / Model（OpenAI 视觉兼容格式）。
/// 仅识别图中主要物体的 1 个英文主词 + 最多 3 个备选词。
class PhotoWordVisionService {
  PhotoWordVisionService({
    required Future<EnvConfig> Function() loadConfig,
    http.Client? client,
  }) : this._(loadConfig, client);

  PhotoWordVisionService._(this._loadConfig, this._client);

  final Future<EnvConfig> Function() _loadConfig;
  final http.Client? _client;

  static const String _systemPrompt =
      '你是一个简洁准确的英语识物助手。只识别图片中最主要的一个物体，'
      '给出最常用的 1 个英文单词（单个词，小写原型）以及最多 3 个备选词，并附简洁中文意思。'
      '必须严格返回纯 JSON，不要输出任何额外文字或 Markdown 代码块。';

  static const String _userPrompt =
      '请识别这张图片中最主要物体的英文单词，严格返回如下 JSON：\n'
      '{"primary":{"word":"apple","meaning_zh":"苹果"},'
      '"candidates":[{"word":"fruit","meaning_zh":"水果"}]}\n'
      '要求：\n'
      '1. primary 必须是单个最常见英文单词（小写原型）；\n'
      '2. candidates 最多 3 个相关或相近物体英文单词；\n'
      '3. 若图片模糊或无法辨认任何明确物体，返回 {"primary":{"word":"","meaning_zh":""},"candidates":[]}。';

  Future<PhotoRecognitionResult> recognizeImageFile(String imagePath) async {
    final file = File(imagePath);
    if (!file.existsSync()) {
      throw const PhotoRecognitionException(
        kind: PhotoRecognitionErrorKind.unrecognized,
        userMessage: '找不到所选图片文件，请重新选择图片。',
      );
    }
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      throw const PhotoRecognitionException(
        kind: PhotoRecognitionErrorKind.unrecognized,
        userMessage: '所选图片内容为空，请换一张清晰照片重试。',
      );
    }
    final mime = _detectMimeType(imagePath, bytes);
    return recognizeImageBytes(bytes, mimeType: mime);
  }

  Future<PhotoRecognitionResult> recognizeImageBytes(
    Uint8List bytes, {
    String mimeType = 'image/jpeg',
    Duration timeout = const Duration(seconds: 35),
  }) async {
    final config = await _loadConfig();
    if (!config.hasDeepSeekApiKey) {
      throw const PhotoRecognitionException(
        kind: PhotoRecognitionErrorKind.missingKey,
        userMessage: '尚未配置 AI Key，请前往「我的 → 设置」配置后再使用拍照识词。',
      );
    }

    final baseUrl = config.deepSeekBaseUrl.replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$baseUrl/chat/completions');
    final dataUrl = 'data:$mimeType;base64,${base64Encode(bytes)}';

    final client = _client ?? http.Client();
    final ownsClient = _client == null;

    try {
      final response = await client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${config.deepSeekApiKey.trim()}',
            },
            body: jsonEncode({
              'model': config.deepSeekModel,
              'temperature': 0.2,
              'max_tokens': 260,
              'messages': [
                {'role': 'system', 'content': _systemPrompt},
                {
                  'role': 'user',
                  'content': [
                    {'type': 'text', 'text': _userPrompt},
                    {
                      'type': 'image_url',
                      'image_url': {'url': dataUrl},
                    },
                  ],
                },
              ],
            }),
          )
          .timeout(timeout);

      final bodyText = utf8.decode(response.bodyBytes, allowMalformed: true);

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw PhotoRecognitionException(
          kind: PhotoRecognitionErrorKind.invalidKey,
          userMessage: 'AI Key 无效或权限不足，请检查「我的 → 设置 → AI」中的配置。',
          technicalDetail: 'HTTP ${response.statusCode}',
        );
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final lower = bodyText.toLowerCase();
        if (lower.contains('image_url') ||
            lower.contains('vision') ||
            lower.contains('multimodal') ||
            lower.contains('unknown variant') ||
            lower.contains('does not support image') ||
            lower.contains('invalid type: sequence')) {
          throw PhotoRecognitionException(
            kind: PhotoRecognitionErrorKind.unsupportedModel,
            userMessage:
                '当前配置的模型（${config.deepSeekModel}）暂不支持图片识别，请在「我的 → 设置 → AI」更换支持视觉识图的模型。',
            technicalDetail: 'HTTP ${response.statusCode}',
          );
        }
        throw PhotoRecognitionException(
          kind: PhotoRecognitionErrorKind.unknown,
          userMessage: '识图服务暂时返回异常（HTTP ${response.statusCode}），请检查网络或设置后重试。',
          technicalDetail: bodyText,
        );
      }

      final decoded = jsonDecode(bodyText) as Map<String, dynamic>;
      final choices = decoded['choices'] as List<dynamic>?;
      if (choices == null || choices.isEmpty) {
        throw const PhotoRecognitionException(
          kind: PhotoRecognitionErrorKind.unrecognized,
          userMessage: '没能认出图中的物体，请换一张主体更清晰的照片重试。',
        );
      }
      final first = choices.first as Map<String, dynamic>;
      final message = first['message'] as Map<String, dynamic>?;
      final content = _extractMessageText(message?['content']);
      return parseRecognitionJson(content);
    } on PhotoRecognitionException {
      rethrow;
    } on SocketException catch (e) {
      throw PhotoRecognitionException(
        kind: PhotoRecognitionErrorKind.network,
        userMessage: '网络连接失败，请检查网络或代理设置后重试。',
        technicalDetail: e.message,
      );
    } on TimeoutException {
      throw const PhotoRecognitionException(
        kind: PhotoRecognitionErrorKind.network,
        userMessage: '识图请求超时，请检查网络连接后重试。',
      );
    } on http.ClientException catch (e) {
      throw PhotoRecognitionException(
        kind: PhotoRecognitionErrorKind.network,
        userMessage: '网络请求异常，请检查网络或 Base URL 后重试。',
        technicalDetail: e.message,
      );
    } catch (e) {
      throw PhotoRecognitionException(
        kind: PhotoRecognitionErrorKind.unrecognized,
        userMessage: '未能解析识图结果，请换一张照片或稍后重试。',
        technicalDetail: e.toString(),
      );
    } finally {
      if (ownsClient) {
        client.close();
      }
    }
  }

  /// 解析 AI 返回的 JSON（兼容 ```json 代码块与简单对象格式）
  static PhotoRecognitionResult parseRecognitionJson(String rawText) {
    final jsonText = _extractJsonObject(rawText);
    if (jsonText.isEmpty) {
      throw const PhotoRecognitionException(
        kind: PhotoRecognitionErrorKind.unrecognized,
        userMessage: '没能认出图中的物体，请换一张主体更清晰的照片重试。',
      );
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(jsonText);
    } catch (_) {
      throw const PhotoRecognitionException(
        kind: PhotoRecognitionErrorKind.unrecognized,
        userMessage: '没能认出图中的物体，请换一张主体更清晰的照片重试。',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const PhotoRecognitionException(
        kind: PhotoRecognitionErrorKind.unrecognized,
        userMessage: '没能认出图中的物体，请换一张主体更清晰的照片重试。',
      );
    }

    PhotoWordCandidate? parseCandidate(dynamic item) {
      if (item is! Map) return null;
      final map = Map<String, dynamic>.from(item);
      final rawWord = (map['word'] as String? ?? '').trim().toLowerCase();
      final cleanWord = rawWord
          .replaceAll(RegExp(r'[^a-zA-Z\- ]'), '')
          .trim()
          .toLowerCase();
      if (cleanWord.isEmpty) return null;
      final meaning =
          (map['meaning_zh'] as String? ??
                  map['meaning'] as String? ??
                  map['zh'] as String? ??
                  '')
              .trim();
      return PhotoWordCandidate(word: cleanWord, meaningZh: meaning);
    }

    PhotoWordCandidate? primary = parseCandidate(decoded['primary']);
    primary ??= parseCandidate(decoded);

    if (primary == null) {
      throw const PhotoRecognitionException(
        kind: PhotoRecognitionErrorKind.unrecognized,
        userMessage: '没能认出图中的物体，请换一张主体更清晰的照片重试。',
      );
    }

    final seen = <String>{primary.word};
    final candidates = <PhotoWordCandidate>[];
    final rawCandidates = decoded['candidates'];
    if (rawCandidates is List) {
      for (final item in rawCandidates) {
        final cand = parseCandidate(item);
        if (cand != null && seen.add(cand.word)) {
          candidates.add(cand);
          if (candidates.length >= 3) break;
        }
      }
    }

    return PhotoRecognitionResult(primary: primary, candidates: candidates);
  }

  static String _extractMessageText(dynamic content) {
    if (content is String) return content.trim();
    if (content is List) {
      return content
          .whereType<Map>()
          .map((m) => (m['text'] as String?) ?? '')
          .join('\n')
          .trim();
    }
    return '';
  }

  static String _extractJsonObject(String raw) {
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    if (start >= 0 && end > start) {
      return raw.substring(start, end + 1);
    }
    return '';
  }

  static String _detectMimeType(String imagePath, Uint8List bytes) {
    if (bytes.length >= 4 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'image/png';
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'image/jpeg';
    }
    final ext = p.extension(imagePath).toLowerCase();
    return switch (ext) {
      '.png' => 'image/png',
      '.webp' => 'image/webp',
      _ => 'image/jpeg',
    };
  }
}

final photoWordVisionServiceProvider = Provider<PhotoWordVisionService>((ref) {
  return PhotoWordVisionService(
    loadConfig: () => ref.read(envConfigProvider.future),
  );
});
