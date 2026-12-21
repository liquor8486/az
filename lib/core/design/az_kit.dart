import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';

enum AzButtonVariant { primary, accent, secondary, ghost, danger }

enum AzBadgeTone { neutral, accent, amber, ink }

/// 苹果式纯白卡片（圆角 22、轻阴影 黑 5% 透明 模糊 12 偏移 y=2）
class AzSurfaceCard extends StatefulWidget {
  const AzSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.radius = AzTheme.cardRadius,
    this.color,
    this.selected = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final bool selected;
  final VoidCallback? onTap;

  @override
  State<AzSurfaceCard> createState() => _AzSurfaceCardState();
}

class _AzSurfaceCardState extends State<AzSurfaceCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final interactive = widget.onTap != null;

    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      padding: widget.padding,
      decoration: AzTheme.appleCardDecoration(
        context,
        radius: widget.radius,
        color: widget.color,
        hovered: interactive && _hovered,
        selected: widget.selected,
      ),
      child: widget.child,
    );

    if (!interactive) return box;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(onTap: widget.onTap, child: box),
    );
  }
}

/// 苹果式按钮：主按钮苹果蓝胶囊白字半粗，次要操作纯文字蓝字
class AzKeycapButton extends StatefulWidget {
  const AzKeycapButton({
    super.key,
    required this.label,
    this.icon,
    this.trailingIcon,
    this.onPressed,
    this.variant = AzButtonVariant.secondary,
    this.compact = false,
    this.loading = false,
    this.tooltip,
  });

  final String label;
  final IconData? icon;
  final IconData? trailingIcon;
  final VoidCallback? onPressed;
  final AzButtonVariant variant;
  final bool compact;
  final bool loading;
  final String? tooltip;

  @override
  State<AzKeycapButton> createState() => _AzKeycapButtonState();
}

class _AzKeycapButtonState extends State<AzKeycapButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final accent = AzTheme.brandAccent(context);
    final enabled = widget.onPressed != null && !widget.loading;

    final isCapsule =
        widget.variant == AzButtonVariant.primary ||
        widget.variant == AzButtonVariant.accent;

    final (Color bg, Color fg, Color? border) = switch (widget.variant) {
      AzButtonVariant.primary || AzButtonVariant.accent => (
        _hovered && enabled ? accent.withValues(alpha: 0.88) : accent,
        Colors.white,
        null,
      ),
      AzButtonVariant.secondary => (
        Colors.transparent,
        _hovered && enabled ? accent.withValues(alpha: 0.80) : accent,
        null,
      ),
      AzButtonVariant.ghost => (
        Colors.transparent,
        _hovered && enabled ? accent : AzTheme.secondaryTextColor(context),
        null,
      ),
      AzButtonVariant.danger => (
        Colors.transparent,
        AzTheme.dangerRed,
        null,
      ),
    };

    Widget btn = MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? widget.onPressed : null,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: enabled ? 1.0 : 0.45,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            padding: EdgeInsets.symmetric(
              horizontal: isCapsule
                  ? (widget.compact ? 14 : 20)
                  : (widget.compact ? 8 : 10),
              vertical: isCapsule
                  ? (widget.compact ? 7 : 10)
                  : (widget.compact ? 5 : 7),
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(999),
              border: border != null ? Border.all(color: border) : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.loading) ...[
                  SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.8,
                      color: fg,
                    ),
                  ),
                  const SizedBox(width: 7),
                ] else if (widget.icon != null) ...[
                  Icon(
                    widget.icon,
                    size: widget.compact ? 14 : 15.5,
                    color: fg,
                  ),
                  if (widget.label.isNotEmpty) const SizedBox(width: 5),
                ],
                if (widget.label.isNotEmpty)
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: widget.compact ? 12.5 : 13.5,
                      fontWeight: FontWeight.w600,
                      color: fg,
                      height: 1.15,
                    ),
                  ),
                if (widget.trailingIcon != null) ...[
                  const SizedBox(width: 4),
                  Icon(
                    widget.trailingIcon,
                    size: widget.compact ? 13 : 14.5,
                    color: fg.withValues(alpha: 0.85),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null && widget.tooltip!.isNotEmpty) {
      btn = Tooltip(message: widget.tooltip!, child: btn);
    }
    return btn;
  }
}

/// 克制状态标签（无堆叠徽章视觉噪音，使用纯文字或轻灰胶囊）
class AzBadge extends StatelessWidget {
  const AzBadge({
    super.key,
    required this.label,
    this.tone = AzBadgeTone.neutral,
    this.icon,
  });

  final String label;
  final AzBadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final accent = AzTheme.brandAccent(context);
    final scheme = Theme.of(context).colorScheme;

    final (Color bg, Color fg) = switch (tone) {
      AzBadgeTone.neutral => (
        AzTheme.elevatedSurfaceColor(context),
        AzTheme.secondaryTextColor(context),
      ),
      AzBadgeTone.accent => (
        AzTheme.brandSoft(context),
        accent,
      ),
      AzBadgeTone.amber => (
        AzTheme.elevatedSurfaceColor(context),
        AzTheme.secondaryTextColor(context),
      ),
      AzBadgeTone.ink => (
        AzTheme.elevatedSurfaceColor(context),
        scheme.onSurface,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: fg,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// 苹果式分段切换器（浅灰槽 + 纯白浮起选中块）
class AzSegmentedControl<T> extends StatelessWidget {
  const AzSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.expand = false,
  });

  final List<(T value, String label, IconData? icon)> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final isDark = AzTheme.isDark(context);
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark ? AzTheme.darkWell : AzTheme.lightProgressTrack,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (final seg in segments)
            if (expand)
              Expanded(child: _buildItem(context, seg, isDark, scheme))
            else
              _buildItem(context, seg, isDark, scheme),
        ],
      ),
    );
  }

  Widget _buildItem(
    BuildContext context,
    (T, String, IconData?) seg,
    bool isDark,
    ColorScheme scheme,
  ) {
    final isSel = seg.$1 == selected;
    final accent = AzTheme.brandAccent(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => onChanged(seg.$1),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6.5),
          decoration: BoxDecoration(
            color: isSel
                ? (isDark ? const Color(0xFF3A3A3C) : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8.5),
            boxShadow: isSel
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.30 : 0.06,
                      ),
                      blurRadius: 6,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (seg.$3 != null) ...[
                Icon(
                  seg.$3,
                  size: 13.5,
                  color: isSel ? accent : AzTheme.secondaryTextColor(context),
                ),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  seg.$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSel ? FontWeight.w600 : FontWeight.w500,
                    color: isSel
                        ? scheme.onSurface
                        : AzTheme.secondaryTextColor(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 苹果式弹出选择器
class AzPopupSelect<T> extends StatelessWidget {
  const AzPopupSelect({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.leadingIcon,
    this.expand = false,
    this.selectedLabelBuilder,
  });

  final T value;
  final List<(T value, String label)> options;
  final ValueChanged<T> onChanged;
  final IconData? leadingIcon;
  final bool expand;
  final String Function(T value, String fullLabel)? selectedLabelBuilder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final matched = options.firstWhere(
      (o) => o.$1 == value,
      orElse: () => options.first,
    );
    final currentLabel = selectedLabelBuilder != null
        ? selectedLabelBuilder!(matched.$1, matched.$2)
        : matched.$2;

    return PopupMenuButton<T>(
      initialValue: value,
      tooltip: '选择选项',
      onSelected: onChanged,
      position: PopupMenuPosition.under,
      itemBuilder: (ctx) => options
          .map(
            (o) => PopupMenuItem<T>(
              value: o.$1,
              height: 36,
              child: Row(
                children: [
                  Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: o.$1 == value
                        ? AzTheme.brandAccent(ctx)
                        : Colors.transparent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      o.$2,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: o.$1 == value
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: AzTheme.elevatedSurfaceColor(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AzTheme.subtleBorderColor(context)),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              Icon(
                leadingIcon,
                size: 15,
                color: AzTheme.brandAccent(context),
              ),
              const SizedBox(width: 8),
            ],
            if (expand)
              Expanded(
                child: Text(
                  currentLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurface,
                  ),
                ),
              )
            else
              Text(
                currentLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurface,
                ),
              ),
            const SizedBox(width: 6),
            Icon(
              Icons.unfold_more_rounded,
              size: 16,
              color: AzTheme.mutedTextColor(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// 苹果式分组列表行（细线分隔 + 右侧灰字状态 + ›）
class AzSettingRow extends StatefulWidget {
  const AzSettingRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  State<AzSettingRow> createState() => _AzSettingRowState();
}

class _AzSettingRowState extends State<AzSettingRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 13),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: widget.onTap != null && _hovered
                        ? accent
                        : scheme.onSurface,
                  ),
                ),
                if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    widget.subtitle!,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AzTheme.secondaryTextColor(context),
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (widget.trailing != null) ...[
            const SizedBox(width: 12),
            widget.trailing!,
          ] else if (widget.onTap != null) ...[
            const SizedBox(width: 8),
            Text(
              '›',
              style: TextStyle(
                fontSize: 18,
                height: 1,
                color: _hovered ? accent : AzTheme.mutedTextColor(context),
              ),
            ),
          ],
        ],
      ),
    );

    if (widget.onTap == null) return row;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: row,
      ),
    );
  }
}

/// 苹果式 6px 圆角进度条（苹果蓝填充，#E8E8ED 底）
class AzProgressBar extends StatelessWidget {
  const AzProgressBar({
    super.key,
    required this.progress,
    this.height = 6,
  });

  final double progress;
  final double height;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final accent = AzTheme.brandAccent(context);
    final track = AzTheme.progressTrackColor(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: height,
        color: track,
        alignment: Alignment.centerLeft,
        child: clamped <= 0
            ? const SizedBox.shrink()
            : FractionallySizedBox(
                widthFactor: clamped,
                child: Container(
                  height: height,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
      ),
    );
  }
}

/// 分组标题（系统无衬线，无装饰性英文小标题）
class AzEyebrow extends StatelessWidget {
  const AzEyebrow({
    super.key,
    required this.text,
    this.accentDot = false,
    this.color,
  });

  final String text;
  final bool accentDot;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? Theme.of(context).colorScheme.onSurface;
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: fg,
      ),
    );
  }
}
