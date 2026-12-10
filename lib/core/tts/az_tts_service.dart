import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../data/db/database_providers.dart';
import '../../data/db/user_db.dart';
import '../audio/az_audio_controller.dart';
import 'edge_tts_client.dart';

/// TTS 播放结果（标注音频来源：本地缓存 / Edge 在线合成 / 系统离线兜底）
enum TtsSourceKind { cachedEdge, liveEdge, offlineSystem }

class TtsPlayResult {
  const TtsPlayResult({
    required this.source,
    required this.voice,
    this.localPath,
  });

  final TtsSourceKind source;
  final String voice;
  final String? localPath;
}

/// 三层真人感 TTS 调度器：
/// 1. 本地缓存命中 -> 秒播（经由 AzAudioController 支持 0.5x-2.0x 与缓慢听力模式）
/// 2. Edge Neural TTS 实时合成 -> 写入本地缓存 + 索引入 az_user.db -> 播放
/// 3. 离线/网络异常兜底 -> 调用系统原生 flutter_tts
class AzTtsService {
  AzTtsService({
    required UserDatabase userDb,
    required AzAudioController audioController,
    EdgeTtsClient? edgeClient,
  }) : this._(userDb, audioController, edgeClient ?? EdgeTtsClient());

  AzTtsService._(this._userDb, this._audioController, this._edgeClient);

  final UserDatabase _userDb;
  final AzAudioController _audioController;
  final EdgeTtsClient _edgeClient;
  FlutterTts? _offlineTts;

  static String buildCacheKey(String text, String voice) {
    final normalized = '${voice.trim()}|${text.trim()}';
    return sha256.convert(utf8.encode(normalized)).toString();
  }

  Future<Directory> _getCacheDir() async {
    final supportDir = await getApplicationSupportDirectory();
    final cacheDir = Directory(p.join(supportDir.path, 'tts_cache'));
    if (!cacheDir.existsSync()) {
      cacheDir.createSync(recursive: true);
    }
    return cacheDir;
  }

  /// 朗读英文文本（自动缓存 + 统一走 0.5x-2.0x 变速播放器 + 离线兜底）
  Future<TtsPlayResult> speak({
    required String text,
    String voice = 'en-US-JennyNeural',
    String? title,
    String moduleType = 'tts',
  }) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) {
      throw ArgumentError('朗读文本不能为空');
    }

    final cacheKey = buildCacheKey(cleanText, voice);
    final cacheDir = await _getCacheDir();
    final targetFile = File(p.join(cacheDir.path, '$cacheKey.mp3'));

    final track = AzAudioTrack(
      id: cacheKey,
      title: title ?? (cleanText.length > 42 ? '${cleanText.substring(0, 42)}…' : cleanText),
      subtitle: 'Edge Neural TTS · $voice',
      moduleType: moduleType,
      sourceUri: targetFile.path,
    );

    // 1. 优先命中本地缓存
    if (targetFile.existsSync() && targetFile.lengthSync() > 100) {
      await _userDb.upsertAudioCache(
        AudioCacheEntriesCompanion(
          cacheKey: Value(cacheKey),
          sourceTextHash: Value(
            sha256.convert(utf8.encode(cleanText)).toString(),
          ),
          voiceId: Value(voice),
          localPath: Value(targetFile.path),
          fileSizeBytes: Value(targetFile.lengthSync()),
          lastAccessedAt: Value(DateTime.now()),
        ),
      );
      await _audioController.playFile(targetFile.path, track: track);
      return TtsPlayResult(
        source: TtsSourceKind.cachedEdge,
        voice: voice,
        localPath: targetFile.path,
      );
    }

    // 2. 调用 Edge Neural TTS 合成并落盘缓存
    try {
      final mp3Bytes = await _edgeClient.synthesize(
        text: cleanText,
        voice: voice,
      );
      await targetFile.writeAsBytes(mp3Bytes, flush: true);

      await _userDb.upsertAudioCache(
        AudioCacheEntriesCompanion(
          cacheKey: Value(cacheKey),
          sourceTextHash: Value(
            sha256.convert(utf8.encode(cleanText)).toString(),
          ),
          voiceId: Value(voice),
          localPath: Value(targetFile.path),
          fileSizeBytes: Value(mp3Bytes.length),
          lastAccessedAt: Value(DateTime.now()),
        ),
      );

      await _audioController.playFile(targetFile.path, track: track);
      return TtsPlayResult(
        source: TtsSourceKind.liveEdge,
        voice: voice,
        localPath: targetFile.path,
      );
    } catch (_) {
      // 3. 离线兜底：使用系统原生 TTS（按当前倍速映射语速）
      await _speakOfflineFallback(cleanText, voice: voice, track: track);
      return TtsPlayResult(
        source: TtsSourceKind.offlineSystem,
        voice: voice,
      );
    }
  }

  Future<void> _speakOfflineFallback(
    String text, {
    required String voice,
    required AzAudioTrack track,
  }) async {
    _offlineTts ??= FlutterTts();
    final lang = voice.startsWith('en-GB') ? 'en-GB' : 'en-US';
    final rate = _audioController.currentPlaybackRate;
    // flutter_tts 的 speechRate 常见区间 0.0-1.0（0.5 约等于 1.0x）
    final mappedRate = (rate * 0.5).clamp(0.25, 1.0);
    await _offlineTts!.setLanguage(lang);
    await _offlineTts!.setSpeechRate(mappedRate);
    _audioController.setExternalTrackInfo(
      AzAudioTrack(
        id: track.id,
        title: track.title,
        subtitle: '系统离线语音兜底 ($lang)',
        moduleType: track.moduleType,
      ),
    );
    await _offlineTts!.speak(text);
  }

  /// 获取本地 TTS 缓存占用（字节）
  Future<int> getCacheSizeBytes() async {
    final cacheDir = await _getCacheDir();
    if (!cacheDir.existsSync()) return 0;
    var total = 0;
    for (final entity in cacheDir.listSync()) {
      if (entity is File) {
        total += entity.lengthSync();
      }
    }
    return total;
  }

  /// 一键清理本地 TTS 音频缓存
  Future<void> clearCache() async {
    final cacheDir = await _getCacheDir();
    if (cacheDir.existsSync()) {
      for (final entity in cacheDir.listSync()) {
        if (entity is File) {
          try {
            entity.deleteSync();
          } catch (_) {}
        }
      }
    }
    await _userDb.clearAllAudioCacheEntries();
  }
}

final azTtsServiceProvider = Provider<AzTtsService>((ref) {
  return AzTtsService(
    userDb: ref.watch(userDbProvider),
    audioController: ref.watch(azAudioProvider.notifier),
  );
});
