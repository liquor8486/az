import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';

enum AzButtonVariant { primary, accent, secondary, ghost, danger }

enum AzBadgeTone { neutral, accent, amber, ink }

/// 1px 精密切割面板卡片（支持悬停微高亮边框与选中态）
class AzSurfaceCard extends StatefulWidget {
  const AzSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 14,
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
      decoration: AzTheme.surfaceDecoration(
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

/// 机械键帽质感交互按钮（全面取代臃肿原生 Material 大胶囊按钮）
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
    final isDark = AzTheme.isDark(context);
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);
    final enabled = widget.onPressed != null && !widget.loading;

    final (Color bg, Color fg, Color? border) = switch (widget.variant) {
      AzButtonVariant.primary => (
        _hovered && enabled
            ? scheme.onSurface.withValues(alpha: 0.88)
            : scheme.onSurface,
        isDark ? AzTheme.darkFrame : Colors.white,
        null,
      ),
      AzButtonVariant.accent => (
        _hovered && enabled ? accent.withValues(alpha: 0.90) : accent,
        isDark ? const Color(0xFF042F2E) : Colors.white,
        null,
      ),
      AzButtonVariant.secondary => (
        _hovered && enabled
            ? AzTheme.elevatedSurfaceColor(context)
            : AzTheme.cardSurfaceColor(context),
        scheme.onSurface,
        _hovered && enabled
            ? AzTheme.strongBorderColor(context)
            : AzTheme.subtleBorderColor(context),
      ),
      AzButtonVariant.ghost => (
        _hovered && enabled
            ? AzTheme.elevatedSurfaceColor(context)
            : Colors.transparent,
        _hovered ? scheme.onSurface : AzTheme.secondaryTextColor(context),
        null,
      ),
      AzButtonVariant.danger => (
        _hovered && enabled
            ? AzTheme.dangerRed.withValues(alpha: 0.14)
            : AzTheme.dangerRed.withValues(alpha: 0.08),
        AzTheme.dangerRed,
        AzTheme.dangerRed.withValues(alpha: 0.25),
      ),
    };

    Widget btn = MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: enabled ? widget.onPressed : null,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: enabled ? 1.0 : 0.48,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            padding: EdgeInsets.symmetric(
              horizontal: widget.compact ? 10 : 13,
              vertical: widget.compact ? 6 : 8,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(widget.compact ? 7.5 : 9),
              border: border != null ? Border.all(color: border) : null,
              boxShadow: widget.variant == AzButtonVariant.secondary && !isDark
                  ? [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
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
                  if (widget.label.isNotEmpty) const SizedBox(width: 6),
                ],
                if (widget.label.isNotEmpty)
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: widget.compact ? 12 : 12.8,
                      fontWeight: FontWeight.w600,
                      color: fg,
                      height: 1.15,
                    ),
                  ),
                if (widget.trailingIcon != null) ...[
                  const SizedBox(width: 5),
                  Icon(
                    widget.trailingIcon,
                    size: widget.compact ? 13 : 14.5,
                    color: fg.withValues(alpha: 0.75),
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

/// 精密标签徽章（6px 工业切角 + Tabular 数字对齐）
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
    final isDark = AzTheme.isDark(context);
    final accent = AzTheme.brandAccent(context);
    final scheme = Theme.of(context).colorScheme;

    final (Color bg, Color fg, Color? border) = switch (tone) {
      AzBadgeTone.neutral => (
        AzTheme.elevatedSurfaceColor(context),
        AzTheme.secondaryTextColor(context),
        AzTheme.subtleBorderColor(context),
      ),
      AzBadgeTone.accent => (
        AzTheme.brandSoft(context),
        accent,
        accent.withValues(alpha: isDark ? 0.35 : 0.25),
      ),
      AzBadgeTone.amber => (
        AzTheme.warmAmber.withValues(alpha: isDark ? 0.18 : 0.10),
        isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
        AzTheme.warmAmber.withValues(alpha: 0.26),
      ),
      AzBadgeTone.ink => (
        scheme.onSurface,
        isDark ? AzTheme.darkFrame : Colors.white,
        null,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: border != null ? Border.all(color: border, width: 0.8) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11.5, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: fg,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// 定制分段切换器（取代带大勾号的原生 Material SegmentedButton）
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
        color: AzTheme.elevatedSurfaceColor(context),
        borderRadius: BorderRadius.circular(9.5),
        border: Border.all(color: AzTheme.subtleBorderColor(context)),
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
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => onChanged(seg.$1),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5.5),
          decoration: BoxDecoration(
            color: isSel ? AzTheme.cardSurfaceColor(context) : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            border: isSel
                ? Border.all(color: AzTheme.subtleBorderColor(context))
                : null,
            boxShadow: isSel
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.28 : 0.05,
                      ),
                      blurRadius: 4,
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
                  color: isSel
                      ? scheme.onSurface
                      : AzTheme.mutedTextColor(context),
                ),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  seg.$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                    color: isSel
                        ? scheme.onSurface
                        : AzTheme.mutedTextColor(context),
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

/// 定制键帽弹出选择器（彻底取代丑陋的原生 DropdownButton）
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
                        fontSize: 12.5,
                        fontWeight: o.$1 == value
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7.5),
        decoration: BoxDecoration(
          color: AzTheme.cardSurfaceColor(context),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: AzTheme.subtleBorderColor(context)),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              Icon(
                leadingIcon,
                size: 14.5,
                color: AzTheme.brandAccent(context),
              ),
              const SizedBox(width: 7),
            ],
            if (expand)
              Expanded(
                child: Text(
                  currentLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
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
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            const SizedBox(width: 6),
            Icon(
              Icons.unfold_more_rounded,
              size: 15,
              color: AzTheme.mutedTextColor(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// 精致分组设置行（取代简陋的 Material ListTile）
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
    final tint = widget.iconColor ?? AzTheme.brandAccent(context);
    final isDark = AzTheme.isDark(context);

    final row = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: widget.onTap != null && _hovered
            ? AzTheme.elevatedSurfaceColor(context)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          if (widget.icon != null) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: isDark ? 0.18 : 0.10),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: tint.withValues(alpha: isDark ? 0.28 : 0.16),
                ),
              ),
              alignment: Alignment.center,
              child: Icon(widget.icon, size: 16, color: tint),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    widget.subtitle!,
                    style: TextStyle(
                      fontSize: 12,
                      color: AzTheme.mutedTextColor(context),
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (widget.trailing != null) ...[
            const SizedBox(width: 10),
            widget.trailing!,
          ] else if (widget.onTap != null) ...[
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AzTheme.mutedTextColor(context),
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
      child: GestureDetector(onTap: widget.onTap, child: row),
    );
  }
}

/// 杂志级大写追踪眉标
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
    final fg = color ?? AzTheme.mutedTextColor(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (accentDot) ...[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: AzTheme.brandAccent(context),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            text.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.25,
              color: fg,
            ),
          ),
        ),
      ],
    );
  }
}
