import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

/// 免配置的 Microsoft Edge Neural TTS 客户端（纯 Dart WebSocket 实现）
/// 输出高质量真人感 MP3 字节流，供本地缓存后交由 media_kit 统一 0.5x-2.0x 变速播放。
class EdgeTtsClient {
  static const String _trustedClientToken = '6A5AA1D4EAFF4E9FB37E23D68491D6F4';
  static const String _chromiumFullVersion = '130.0.2849.68';
  static const String _secMsGecVersion = '1-$_chromiumFullVersion';
  static const String _wssBaseUrl =
      'wss://speech.platform.bing.com/consumer/speech/synthesize/readaloud/edge/v1';

  static const _uuid = Uuid();

  /// 常用真人感英语神经语音列表
  static const Map<String, String> recommendedVoices = {
    'en-US-JennyNeural': '美式英语 · Jenny（自然女声）',
    'en-US-AriaNeural': '美式英语 · Aria（清晰女声）',
    'en-US-GuyNeural': '美式英语 · Guy（沉稳男声）',
    'en-GB-SoniaNeural': '英式英语 · Sonia（标准女声）',
    'en-GB-RyanNeural': '英式英语 · Ryan（标准男声）',
  };

  /// 生成 Microsoft Edge TTS 所需的 Sec-MS-GEC 安全令牌（基于 5 分钟窗口的 Windows FileTime）
  static String generateSecMsGec({DateTime? nowUtc}) {
    final now = (nowUtc ?? DateTime.now().toUtc());
    const winEpochOffsetSeconds = 11644473600;
    var ticksSeconds =
        (now.millisecondsSinceEpoch ~/ 1000) + winEpochOffsetSeconds;
    ticksSeconds -= ticksSeconds % 300;
    final ticks = ticksSeconds * 10000000;
    final raw = '$ticks$_trustedClientToken';
    return sha256.convert(utf8.encode(raw)).toString().toUpperCase();
  }

  /// 合成指定文本为 MP3 字节数组
  Future<Uint8List> synthesize({
    required String text,
    String voice = 'en-US-JennyNeural',
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) {
      throw ArgumentError('合成文本不能为空');
    }

    final connectionId = _uuid.v4().replaceAll('-', '');
    final secMsGec = generateSecMsGec();
    final url =
        '$_wssBaseUrl?TrustedClientToken=$_trustedClientToken'
        '&ConnectionId=$connectionId'
        '&Sec-MS-GEC=$secMsGec'
        '&Sec-MS-GEC-Version=$_secMsGecVersion';

    final ws = await WebSocket.connect(
      url,
      headers: <String, dynamic>{
        'Pragma': 'no-cache',
        'Cache-Control': 'no-cache',
        'Origin': 'chrome-extension://jdiccldimpdaibmpdkjnbmckianbfold',
        'Accept-Encoding': 'gzip, deflate, br',
        'Accept-Language': 'en-US,en;q=0.9',
        'User-Agent':
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
            '(KHTML, like Gecko) Chrome/$_chromiumFullVersion Safari/537.36 '
            'Edg/$_chromiumFullVersion',
      },
    ).timeout(timeout);

    final audioBuilder = BytesBuilder(copy: false);
    final completer = Completer<Uint8List>();

    final sub = ws.listen(
      (dynamic message) {
        if (message is String) {
          if (message.contains('Path:turn.end')) {
            if (!completer.isCompleted) {
              completer.complete(audioBuilder.toBytes());
            }
          }
        } else if (message is List<int>) {
          final bytes = message is Uint8List
              ? message
              : Uint8List.fromList(message);
          if (bytes.length < 2) return;
          final headerLen = (bytes[0] << 8) | bytes[1];
          final dataOffset = 2 + headerLen;
          if (dataOffset <= bytes.length) {
            final header = utf8.decode(
              bytes.sublist(2, dataOffset),
              allowMalformed: true,
            );
            if (header.contains('Path:audio')) {
              audioBuilder.add(bytes.sublist(dataOffset));
            }
          }
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!completer.isCompleted) {
          completer.completeError(error, stackTrace);
        }
      },
      onDone: () {
        if (!completer.isCompleted) {
          final collected = audioBuilder.toBytes();
          if (collected.isNotEmpty) {
            completer.complete(collected);
          } else {
            completer.completeError(
              const EdgeTtsException('Edge Neural TTS 未返回音频数据'),
            );
          }
        }
      },
    );

    try {
      final timestamp = _rfc1123Timestamp();
      final configPayload =
          'X-Timestamp:$timestamp\r\n'
          'Content-Type:application/json; charset=utf-8\r\n'
          'Path:speech.config\r\n\r\n'
          '{"context":{"synthesis":{"audio":{"metadataoptions":{'
          '"sentenceBoundaryEnabled":"false","wordBoundaryEnabled":"false"},'
          '"outputFormat":"audio-24khz-48kbitrate-mono-mp3"}}}}\r\n';
      ws.add(configPayload);

      final requestId = _uuid.v4().replaceAll('-', '');
      final escapedText = _escapeXml(cleanText);
      final ssml =
          "<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' xml:lang='en-US'>"
          "<voice name='$voice'>"
          "<prosody pitch='+0Hz' rate='+0%' volume='+0%'>$escapedText</prosody>"
          '</voice></speak>';

      final ssmlPayload =
          'X-RequestId:$requestId\r\n'
          'Content-Type:application/ssml+xml\r\n'
          'X-Timestamp:${timestamp}Z\r\n'
          'Path:ssml\r\n\r\n'
          '$ssml';
      ws.add(ssmlPayload);

      final result = await completer.future.timeout(timeout);
      if (result.isEmpty) {
        throw const EdgeTtsException('Edge Neural TTS 合成结果为空');
      }
      return result;
    } finally {
      await sub.cancel();
      await ws.close();
    }
  }

  static String _escapeXml(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  static String _rfc1123Timestamp() {
    final now = DateTime.now().toUtc();
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    String two(int n) => n.toString().padLeft(2, '0');
    return '${weekdays[now.weekday - 1]} ${months[now.month - 1]} '
        '${two(now.day)} ${now.year} ${two(now.hour)}:${two(now.minute)}:'
        '${two(now.second)} GMT+0000 (Coordinated Universal Time)';
  }
}

class EdgeTtsException implements Exception {
  const EdgeTtsException(this.message);
  final String message;

  @override
  String toString() => 'EdgeTtsException: $message';
}
