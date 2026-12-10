import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../config/env_config.dart';

class DeepSeekMessage {
  const DeepSeekMessage({required this.role, required this.content});

  final String role;
  final String content;

  Map<String, String> toJson() => {'role': role, 'content': content};
}

class TranslationResult {
  const TranslationResult({
    required this.sourceText,
    required this.translatedText,
    required this.sourceLang,
    required this.targetLang,
    this.grammarNotes = '',
    this.keyVocabulary = const <String>[],
  });

  final String sourceText;
  final String translatedText;
  final String sourceLang;
  final String targetLang;
  final String grammarNotes;
  final List<String> keyVocabulary;
}

class MissingApiKeyException implements Exception {
  const MissingApiKeyException();

  @override
  String toString() =>
      '尚未配置 DeepSeek API Key，请在项目根目录 .env 文件或设置页中填入 DEEPSEEK_API_KEY。';
}

class DeepSeekApiException implements Exception {
  const DeepSeekApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      statusCode != null ? 'DeepSeek API ($statusCode): $message' : message;
}

/// DeepSeek OpenAI 兼容客户端（用于句子中英互译、句型拆解与 AI 英语对话）
class DeepSeekService {
  DeepSeekService({required Future<EnvConfig> Function() loadConfig})
    : this._(loadConfig);

  DeepSeekService._(this._loadConfig);

  final Future<EnvConfig> Function() _loadConfig;

  /// 中英互译（同时返回简明句型解析与重点词汇）
  Future<TranslationResult> translateSentence(
    String text, {
    String sourceLang = 'auto',
    String targetLang = 'auto',
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) {
      throw ArgumentError('待翻译句子不能为空');
    }

    final directionHint = targetLang == 'auto'
        ? '自动识别语言：若是中文则译为自然地道的英文，若是英文则译为流畅准确的中文。'
        : '将源文本从 $sourceLang 翻译为 $targetLang。';

    final rawReply = await chat(
      messages: [
        DeepSeekMessage(
          role: 'user',
          content:
              '$directionHint\n'
              '请严格以纯 JSON 格式返回（不要包裹 Markdown 代码块），字段如下：\n'
              '{"source_lang":"zh或en","target_lang":"en或zh",'
              '"translation":"译文","grammar_notes":"一句话句型或语法要点（中文）",'
              '"key_vocabulary":["核心词或短语 - 中文释义"]}\n\n'
              '原文：$clean',
        ),
      ],
      systemPrompt: '你是专业的中英双语翻译与英语学习导师，译文自然地道、解析精炼准确。',
      temperature: 0.2,
    );

    try {
      final jsonText = _extractJsonObject(rawReply);
      final map = jsonDecode(jsonText) as Map<String, dynamic>;
      return TranslationResult(
        sourceText: clean,
        translatedText: (map['translation'] as String? ?? rawReply).trim(),
        sourceLang: (map['source_lang'] as String? ?? sourceLang).trim(),
        targetLang: (map['target_lang'] as String? ?? targetLang).trim(),
        grammarNotes: (map['grammar_notes'] as String? ?? '').trim(),
        keyVocabulary:
            ((map['key_vocabulary'] as List<dynamic>?) ?? const <dynamic>[])
                .map((e) => e.toString())
                .toList(),
      );
    } catch (_) {
      return TranslationResult(
        sourceText: clean,
        translatedText: rawReply.trim(),
        sourceLang: sourceLang,
        targetLang: targetLang,
      );
    }
  }

  /// 通用 DeepSeek 对话接口（可用于 AI 英语陪练、语法问答等）
  Future<String> chat({
    required List<DeepSeekMessage> messages,
    String? systemPrompt,
    double temperature = 0.7,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final config = await _loadConfig();
    if (!config.hasDeepSeekApiKey) {
      throw const MissingApiKeyException();
    }

    final baseUrl = config.deepSeekBaseUrl.replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$baseUrl/chat/completions');

    final payloadMessages = <Map<String, String>>[
      if (systemPrompt != null && systemPrompt.trim().isNotEmpty)
        {'role': 'system', 'content': systemPrompt.trim()},
      ...messages.map((m) => m.toJson()),
    ];

    final response = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${config.deepSeekApiKey.trim()}',
          },
          body: jsonEncode({
            'model': config.deepSeekModel,
            'messages': payloadMessages,
            'temperature': temperature,
          }),
        )
        .timeout(timeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw DeepSeekApiException(
        '请求失败: ${response.body}',
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes))
        as Map<String, dynamic>;
    final choices = decoded['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw const DeepSeekApiException('DeepSeek 返回内容为空');
    }
    final first = choices.first as Map<String, dynamic>;
    final message = first['message'] as Map<String, dynamic>?;
    final content = (message?['content'] as String?) ?? '';
    return content.trim();
  }

  static String _extractJsonObject(String raw) {
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    if (start >= 0 && end > start) {
      return raw.substring(start, end + 1);
    }
    return raw;
  }
}

final deepSeekServiceProvider = Provider<DeepSeekService>((ref) {
  return DeepSeekService(loadConfig: () => ref.read(envConfigProvider.future));
});
