import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/design/az_kit.dart';

/// 2x2 精密课程矩阵单砖（带编号、实时统计徽章、图标与微边线悬停反馈）
class ModuleBentoCard extends StatelessWidget {
  const ModuleBentoCard({
    super.key,
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.metric,
    required this.icon,
    required this.onTap,
  });

  final String stepNumber;
  final String title;
  final String subtitle;
  final String metric;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    return AzSurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AzTheme.brandSoft(context),
                  borderRadius: BorderRadius.circular(7),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 14, color: accent),
              ),
              const SizedBox(width: 8),
              AzBadge(label: metric),
              const Spacer(),
              Text(
                stepNumber,
                style: AzTheme.monoMetricStyle(context, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.8,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.8,
                        color: AzTheme.mutedTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_outward_rounded,
                size: 15,
                color: AzTheme.mutedTextColor(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
