import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';

/// 实时声学频谱波形组件（支持播放态谐波律动 + 点击/拖拽进度跳转）
class AzAcousticWaveform extends StatefulWidget {
  const AzAcousticWaveform({
    super.key,
    required this.seedText,
    this.isPlaying = false,
    this.isSlowMode = false,
    this.progress = 0.0,
    this.barCount = 38,
    this.height = 28,
    this.onSeekRatio,
  });

  final String seedText;
  final bool isPlaying;
  final bool isSlowMode;
  final double progress;
  final int barCount;
  final double height;
  final ValueChanged<double>? onSeekRatio;

  @override
  State<AzAcousticWaveform> createState() => _AzAcousticWaveformState();
}

class _AzAcousticWaveformState extends State<AzAcousticWaveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AzAcousticWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isPlaying && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<double> _computeEnvelope() {
    final text = widget.seedText.isEmpty ? 'AZ Acoustic Studio' : widget.seedText;
    var hash = 2166136261;
    for (final code in text.codeUnits) {
      hash ^= code;
      hash = (hash * 16777619) & 0x7FFFFFFF;
    }

    final bars = <double>[];
    for (var i = 0; i < widget.barCount; i++) {
      final t = i / math.max(1, widget.barCount - 1);
      // 模拟真实人声语句的包络起伏（句首起音、句中重音峰、呼吸停顿、句尾收音）
      final window = math.sin(t * math.pi);
      final syllableA = math.sin((t * 13.0) + (hash % 17) * 0.35).abs();
      final syllableB = math.cos((t * 23.0) + (hash % 31) * 0.21).abs();
      final raw = 0.20 + (0.45 * syllableA + 0.35 * syllableB) * (0.35 + 0.65 * window);
      bars.add(raw.clamp(0.18, 0.98));
    }
    return bars;
  }

  void _handleLocalOffset(Offset localPos, double maxWidth) {
    if (widget.onSeekRatio == null || maxWidth <= 0) return;
    final ratio = (localPos.dx / maxWidth).clamp(0.0, 1.0);
    widget.onSeekRatio!(ratio);
  }

  @override
  Widget build(BuildContext context) {
    final accent = AzTheme.brandAccent(context);
    final isDark = AzTheme.isDark(context);
    final inactiveColor = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : const Color(0xFF0F172A).withValues(alpha: 0.14);
    final envelope = _computeEnvelope();

    return LayoutBuilder(
      builder: (context, constraints) {
        final paintWidget = AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              size: Size(constraints.maxWidth, widget.height),
              painter: _AcousticWaveformPainter(
                envelope: envelope,
                phase: _controller.value * 2 * math.pi,
                isPlaying: widget.isPlaying,
                isSlowMode: widget.isSlowMode,
                progress: widget.progress.clamp(0.0, 1.0),
                activeColor: accent,
                inactiveColor: inactiveColor,
              ),
            );
          },
        );

        if (widget.onSeekRatio == null) return paintWidget;

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) =>
                _handleLocalOffset(d.localPosition, constraints.maxWidth),
            onHorizontalDragUpdate: (d) =>
                _handleLocalOffset(d.localPosition, constraints.maxWidth),
            child: paintWidget,
          ),
        );
      },
    );
  }
}

class _AcousticWaveformPainter extends CustomPainter {
  const _AcousticWaveformPainter({
    required this.envelope,
    required this.phase,
    required this.isPlaying,
    required this.isSlowMode,
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
  });

  final List<double> envelope;
  final double phase;
  final bool isPlaying;
  final bool isSlowMode;
  final double progress;
  final Color activeColor;
  final Color inactiveColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (envelope.isEmpty || size.width <= 0 || size.height <= 0) return;

    final count = envelope.length;
    final step = size.width / count;
    final barWidth = (step * 0.56).clamp(2.0, 4.2);
    final radius = Radius.circular(barWidth / 2);
    final centerY = size.height / 2;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.fill;
    final liveIdlePaint = Paint()
      ..color = activeColor.withValues(alpha: 0.52)
      ..style = PaintingStyle.fill;
    final inactivePaint = Paint()
      ..color = inactiveColor
      ..style = PaintingStyle.fill;

    for (var i = 0; i < count; i++) {
      final ratio = i / math.max(1, count - 1);
      var amp = envelope[i];

      if (isPlaying) {
        final speedFactor = isSlowMode ? 0.65 : 1.0;
        final wave = math.sin(phase * speedFactor + i * 0.52) * 0.22;
        amp = (amp * 0.78 + 0.22 + wave).clamp(0.16, 1.0);
      }

      final barHeight = (amp * size.height).clamp(3.5, size.height);
      final x = i * step + (step - barWidth) / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x + barWidth / 2, centerY),
          width: barWidth,
          height: barHeight,
        ),
        radius,
      );

      final Paint chosenPaint;
      if (progress > 0.001) {
        chosenPaint = ratio <= progress ? activePaint : inactivePaint;
      } else if (isPlaying) {
        chosenPaint = liveIdlePaint;
      } else {
        chosenPaint = inactivePaint;
      }

      canvas.drawRRect(rect, chosenPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AcousticWaveformPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.isPlaying != isPlaying ||
        oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.envelope.length != envelope.length;
  }
}
