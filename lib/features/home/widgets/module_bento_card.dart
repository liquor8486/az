import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';

/// 极简单色编号学习路径卡片（去彩虹色块，用克制编号 + 柔和浮影展现呼吸感）
class ModuleBentoCard extends StatefulWidget {
  const ModuleBentoCard({
    super.key,
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String stepNumber;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<ModuleBentoCard> createState() => _ModuleBentoCardState();
}

class _ModuleBentoCardState extends State<ModuleBentoCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = AzTheme.brandAccent(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _hovered ? -2.5 : 0.0, 0),
          padding: const EdgeInsets.all(20),
          decoration: AzTheme.floatingCardDecoration(
            context,
            radius: 22,
            hovered: _hovered,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    widget.stepNumber,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: _hovered
                          ? accent
                          : scheme.onSurfaceVariant.withValues(alpha: 0.65),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    widget.icon,
                    size: 19,
                    color: _hovered ? accent : scheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  AnimatedSlide(
                    duration: const Duration(milliseconds: 160),
                    offset: _hovered ? const Offset(0.18, 0) : Offset.zero,
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: _hovered
                          ? accent
                          : scheme.onSurfaceVariant.withValues(alpha: 0.45),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                widget.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
