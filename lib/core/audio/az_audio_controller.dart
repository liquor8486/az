import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 当前正在播放的音频元数据
class AzAudioTrack {
  const AzAudioTrack({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.moduleType = 'listening',
    this.sourceUri = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final String moduleType;
  final String sourceUri;
}

/// 全局音频播放状态（支撑所有模块的 0.5x-2.0x 变速与缓慢听力模式）
class AzAudioState {
  const AzAudioState({
    this.currentTrack,
    this.isPlaying = false,
    this.isBuffering = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.playbackRate = 1.0,
    this.normalRate = 1.0,
    this.slowModeRate = 0.70,
    this.isSlowMode = false,
    this.isLooping = false,
    this.errorMessage,
  });

  final AzAudioTrack? currentTrack;
  final bool isPlaying;
  final bool isBuffering;
  final Duration position;
  final Duration duration;

  /// 当前实际播放倍速（范围 0.5x - 2.0x）
  final double playbackRate;

  /// 退出缓慢听力模式时恢复的常规倍速
  final double normalRate;

  /// 缓慢听力模式的默认倍速（默认 0.70x，可调 0.50x - 0.85x）
  final double slowModeRate;

  /// 是否处于缓慢听力模式
  final bool isSlowMode;

  /// 单曲/单句循环
  final bool isLooping;

  final String? errorMessage;

  static const double minRate = 0.5;
  static const double maxRate = 2.0;

  static const List<double> presetRates = [
    0.5,
    0.65,
    0.75,
    1.0,
    1.25,
    1.5,
    1.75,
    2.0,
  ];

  bool get hasTrack => currentTrack != null;

  AzAudioState copyWith({
    AzAudioTrack? currentTrack,
    bool clearTrack = false,
    bool? isPlaying,
    bool? isBuffering,
    Duration? position,
    Duration? duration,
    double? playbackRate,
    double? normalRate,
    double? slowModeRate,
    bool? isSlowMode,
    bool? isLooping,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AzAudioState(
      currentTrack: clearTrack ? null : (currentTrack ?? this.currentTrack),
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      playbackRate: playbackRate ?? this.playbackRate,
      normalRate: normalRate ?? this.normalRate,
      slowModeRate: slowModeRate ?? this.slowModeRate,
      isSlowMode: isSlowMode ?? this.isSlowMode,
      isLooping: isLooping ?? this.isLooping,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// 统一全局音频播放控制器（基于 media_kit，三端支持 0.5x-2.0x 变速不变调）
class AzAudioController extends Notifier<AzAudioState> {
  Player? _player;
  final List<StreamSubscription<dynamic>> _subs = [];

  static const _prefSlowRateKey = 'az_slow_mode_rate';
  static const _prefPlaybackRateKey = 'az_last_playback_rate';

  @override
  AzAudioState build() {
    ref.onDispose(_disposePlayer);
    unawaited(_restorePreferences());
    return const AzAudioState();
  }

  Player _ensurePlayer() {
    if (_player != null) return _player!;

    final player = Player(
      configuration: const PlayerConfiguration(
        title: 'AZ English Learning',
      ),
    );
    _player = player;

    _subs.add(
      player.stream.playing.listen((playing) {
        state = state.copyWith(isPlaying: playing);
      }),
    );
    _subs.add(
      player.stream.buffering.listen((buffering) {
        state = state.copyWith(isBuffering: buffering);
      }),
    );
    _subs.add(
      player.stream.position.listen((pos) {
        state = state.copyWith(position: pos);
      }),
    );
    _subs.add(
      player.stream.duration.listen((dur) {
        state = state.copyWith(duration: dur);
      }),
    );
    _subs.add(
      player.stream.error.listen((err) {
        if (err.trim().isNotEmpty) {
          state = state.copyWith(errorMessage: err);
        }
      }),
    );

    return player;
  }

  Future<void> _restorePreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedSlow = prefs.getDouble(_prefSlowRateKey);
      final savedRate = prefs.getDouble(_prefPlaybackRateKey);
      state = state.copyWith(
        slowModeRate: savedSlow != null ? savedSlow.clamp(0.5, 0.85) : 0.70,
        playbackRate: savedRate != null
            ? savedRate.clamp(AzAudioState.minRate, AzAudioState.maxRate)
            : 1.0,
        normalRate: savedRate != null
            ? savedRate.clamp(AzAudioState.minRate, AzAudioState.maxRate)
            : 1.0,
      );
    } catch (_) {}
  }

  /// 播放本地音频文件（用于 TTS 缓存音频、离线演讲音频等）
  Future<void> playFile(String filePath, {required AzAudioTrack track}) async {
    await _playMedia(Media(filePath), track: track);
  }

  /// 播放网络流音频
  Future<void> playUrl(String url, {required AzAudioTrack track}) async {
    await _playMedia(Media(url), track: track);
  }

  Future<void> _playMedia(Media media, {required AzAudioTrack track}) async {
    try {
      final player = _ensurePlayer();
      state = state.copyWith(
        currentTrack: track,
        position: Duration.zero,
        duration: Duration.zero,
        clearError: true,
      );
      await player.open(media, play: true);
      // 保持原声调不变形（Pitch Correction）并应用当前倍速
      await player.setPitch(1.0);
      await player.setRate(state.playbackRate);
      await player.setPlaylistMode(
        state.isLooping ? PlaylistMode.single : PlaylistMode.none,
      );
    } catch (e) {
      state = state.copyWith(errorMessage: '音频播放失败: $e');
    }
  }

  Future<void> togglePlayPause() async {
    final player = _player;
    if (player == null || !state.hasTrack) return;
    await player.playOrPause();
  }

  Future<void> pause() async {
    await _player?.pause();
  }

  Future<void> stop() async {
    await _player?.stop();
    state = state.copyWith(
      isPlaying: false,
      position: Duration.zero,
      clearError: true,
    );
  }

  Future<void> seek(Duration position) async {
    final player = _player;
    if (player == null) return;
    final clamped = position < Duration.zero
        ? Duration.zero
        : (state.duration > Duration.zero && position > state.duration
              ? state.duration
              : position);
    await player.seek(clamped);
  }

  Future<void> seekRelative(Duration delta) async {
    await seek(state.position + delta);
  }

  /// 设置播放倍速（0.5x - 2.0x，变速不变调）
  Future<void> setPlaybackRate(double rate) async {
    final clamped = double.parse(
      rate.clamp(AzAudioState.minRate, AzAudioState.maxRate).toStringAsFixed(2),
    );
    final inSlowZone = clamped <= 0.85 && state.isSlowMode;
    state = state.copyWith(
      playbackRate: clamped,
      normalRate: inSlowZone ? state.normalRate : clamped,
      isSlowMode: inSlowZone,
    );

    if (_player != null) {
      await _player!.setPitch(1.0);
      await _player!.setRate(clamped);
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_prefPlaybackRateKey, clamped);
    } catch (_) {}
  }

  /// 一键切换「缓慢听力模式」
  Future<void> toggleSlowMode() async {
    if (state.isSlowMode) {
      final restored = state.normalRate.clamp(
        AzAudioState.minRate,
        AzAudioState.maxRate,
      );
      state = state.copyWith(isSlowMode: false, playbackRate: restored);
      if (_player != null) {
        await _player!.setPitch(1.0);
        await _player!.setRate(restored);
      }
    } else {
      final savedNormal = state.playbackRate > 0.85 ? state.playbackRate : 1.0;
      final slowRate = state.slowModeRate;
      state = state.copyWith(
        isSlowMode: true,
        normalRate: savedNormal,
        playbackRate: slowRate,
      );
      if (_player != null) {
        await _player!.setPitch(1.0);
        await _player!.setRate(slowRate);
      }
    }
  }

  /// 调整「缓慢听力模式」的目标慢速（0.50x - 0.85x）
  Future<void> setSlowModeRate(double rate) async {
    final clamped = double.parse(rate.clamp(0.50, 0.85).toStringAsFixed(2));
    state = state.copyWith(
      slowModeRate: clamped,
      playbackRate: state.isSlowMode ? clamped : state.playbackRate,
    );
    if (state.isSlowMode && _player != null) {
      await _player!.setPitch(1.0);
      await _player!.setRate(clamped);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_prefSlowRateKey, clamped);
    } catch (_) {}
  }

  Future<void> toggleLoop() async {
    final nextLoop = !state.isLooping;
    state = state.copyWith(isLooping: nextLoop);
    await _player?.setPlaylistMode(
      nextLoop ? PlaylistMode.single : PlaylistMode.none,
    );
  }

  /// 从同步后的个人资料应用默认倍速与缓慢听力倍速
  Future<void> applyProfileRates({
    required double defaultRate,
    required double slowRate,
  }) async {
    final safeNormal = double.parse(
      defaultRate
          .clamp(AzAudioState.minRate, AzAudioState.maxRate)
          .toStringAsFixed(2),
    );
    final safeSlow = double.parse(slowRate.clamp(0.50, 0.85).toStringAsFixed(2));
    final effective = state.isSlowMode ? safeSlow : safeNormal;
    state = state.copyWith(
      normalRate: safeNormal,
      slowModeRate: safeSlow,
      playbackRate: effective,
    );
    if (_player != null) {
      await _player!.setPitch(1.0);
      await _player!.setRate(effective);
    }
  }

  /// 供外部服务读取当前生效的播放倍速
  double get currentPlaybackRate => state.playbackRate;

  /// 供离线系统 TTS 兜底时更新顶部/底部状态条显示
  void setExternalTrackInfo(AzAudioTrack track) {
    state = state.copyWith(
      currentTrack: track,
      position: Duration.zero,
      duration: Duration.zero,
      clearError: true,
    );
  }

  void _disposePlayer() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
    _player?.dispose();
    _player = null;
  }
}

final azAudioProvider = NotifierProvider<AzAudioController, AzAudioState>(
  AzAudioController.new,
);
