import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';
import '../../data/db/content_db.dart';
import '../../data/db/database_providers.dart';

/// Phase 1–3 模块优雅预告页（直接展示该模块已预置入库的数据量，确认双库底座贯通）
class ModulePlaceholderPage extends ConsumerWidget {
  const ModulePlaceholderPage({
    super.key,
    required this.title,
    required this.phaseLabel,
    required this.description,
    required this.icon,
    required this.countExtractor,
  });

  final String title;
  final String phaseLabel;
  final String description;
  final IconData icon;
  final String Function(ContentStats stats) countExtractor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(contentStatsProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = AzTheme.isDark(context);

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AzTheme.cardSurfaceColor(context),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AzTheme.subtleBorderColor(context)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AzTheme.brandTeal.withValues(
                      alpha: isDark ? 0.2 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 30, color: scheme.primary),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AzTheme.elevatedSurfaceColor(context),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AzTheme.subtleBorderColor(context),
                    ),
                  ),
                  child: Text(
                    '$phaseLabel · 即将上线',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 22),
                statsAsync.when(
                  loading: () => const CircularProgressIndicator(),
                  error: (e, _) => Text('数据库加载失败：$e'),
                  data: (stats) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: AzTheme.brandTeal.withValues(
                        alpha: isDark ? 0.14 : 0.08,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AzTheme.brandTeal.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '预置数据已就绪：${countExtractor(stats)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () => context.go('/home'),
                  icon: const Icon(Icons.arrow_back_rounded, size: 17),
                  label: const Text('返回首页试听台'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
