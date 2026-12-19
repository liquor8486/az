import 'package:material_ui/material_ui.dart';

/// 前台学习场景计时器：
/// - 仅在应用处于前台（AppLifecycleState.resumed）时累计时长；
/// - 切后台/最小化/失焦立即暂停，绝不后台偷偷计时；
/// - 退出场景调用 settle() 一次性结算真实有效秒数并交由调用方落盘。
class ForegroundStudyTimer with WidgetsBindingObserver {
  ForegroundStudyTimer({
    required this.moduleType,
    required this.targetId,
    required this.onSettle,
    DateTime Function()? clock,
    this.observeLifecycle = true,
  }) : _clock = clock ?? DateTime.now;

  final String moduleType;
  final String targetId;
  final Future<void> Function(int elapsedSeconds) onSettle;
  final DateTime Function() _clock;
  final bool observeLifecycle;

  DateTime? _segmentStart;
  Duration _accumulated = Duration.zero;
  bool _started = false;
  bool _settled = false;

  bool get isRunning => _segmentStart != null && !_settled;

  /// 当前已累计的前台秒数（含正在进行的片段）
  int get elapsedSeconds {
    var total = _accumulated;
    if (_segmentStart != null) {
      final delta = _clock().difference(_segmentStart!);
      if (!delta.isNegative) {
        total += delta;
      }
    }
    return total.inSeconds;
  }

  /// 进入学习场景时启动计时
  void start() {
    if (_started || _settled) return;
    _started = true;
    if (observeLifecycle) {
      WidgetsBinding.instance.addObserver(this);
    }
    _segmentStart = _clock();
  }

  /// 暂停计时（切后台或失焦时自动触发）
  void pause() {
    if (_segmentStart == null || _settled) return;
    final delta = _clock().difference(_segmentStart!);
    if (!delta.isNegative) {
      _accumulated += delta;
    }
    _segmentStart = null;
  }

  /// 回到前台时恢复计时
  void resume() {
    if (!_started || _settled || _segmentStart != null) return;
    _segmentStart = _clock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      resume();
    } else {
      // inactive / hidden / paused / detached 全部暂停，绝不后台计时
      pause();
    }
  }

  /// 退出学习场景时一次性结算并解绑生命周期监听
  Future<int> settle() async {
    if (_settled) return 0;
    pause();
    _settled = true;
    if (observeLifecycle) {
      WidgetsBinding.instance.removeObserver(this);
    }
    final seconds = _accumulated.inSeconds;
    if (seconds > 0) {
      await onSettle(seconds);
    }
    return seconds;
  }
}

/// 统一学习时长文案格式（供今日页与个人中心同源复用）
String formatStudyDurationFull(int totalSeconds) {
  if (totalSeconds <= 0) return '0 分钟';
  final hours = totalSeconds ~/ 3600;
  final mins = (totalSeconds % 3600) ~/ 60;
  if (hours > 0) return '$hours 小时 $mins 分';
  if (mins > 0) return '$mins 分钟';
  return '<1 分钟';
}

/// 简短数值 + 单位拆分（用于大字号指标条）
({String value, String unit}) formatStudyDurationParts(int totalSeconds) {
  if (totalSeconds <= 0) return (value: '0', unit: '分钟');
  if (totalSeconds < 60) return (value: '<1', unit: '分钟');
  final mins = totalSeconds ~/ 60;
  return (value: '$mins', unit: '分钟');
}
