import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';
import '../../data/db/content_db.dart';
import '../../data/db/database_providers.dart';

/// 苹果极简模块预告页（展示已预置入库的数据量）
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

    return Scaffold(
      backgroundColor: AzTheme.canvasColor(context),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(32),
            decoration: AzTheme.floatingCardDecoration(context, radius: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 28, color: scheme.primary),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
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
                const SizedBox(height: 20),
                statsAsync.when(
                  loading: () => const CircularProgressIndicator(strokeWidth: 2),
                  error: (e, _) => Text('数据加载失败：$e'),
                  data: (stats) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: AzTheme.elevatedSurfaceColor(context),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: AzTheme.slowAccent(context),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          '预置内容已就绪 · ${countExtractor(stats)}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: () => context.go('/home'),
                  icon: const Icon(Icons.arrow_back_rounded, size: 17),
                  label: const Text('返回首页'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
