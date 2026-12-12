import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/az_theme.dart';
import '../../../../core/update/app_update_service.dart';

/// 个人中心「版本与更新」卡片：展示当前版本、检查 GitHub Releases 最新版并提供下载直链。
class UpdateCheckCard extends ConsumerWidget {
  const UpdateCheckCard({super.key});

  String _summarizeNotes(String raw) {
    final lines = raw
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty && !l.startsWith('---'))
        .take(4)
        .toList();
    return lines.join('\n');
  }

  Future<void> _openOrCopy(BuildContext context, String url, String label) async {
    final opened = await AppUpdateService.openExternalUrl(url);
    if (!opened) {
      await Clipboard.setData(ClipboardData(text: url));
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          opened ? '已在浏览器打开$label' : '已复制$label链接到剪贴板：$url',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateProvider);
    final theme = Theme.of(context);
    final hasUpdate = update.hasUpdate;
    final latest = update.latest;

    final (statusText, statusBg, statusFg) = switch (update.phase) {
      AppUpdatePhase.checking => (
        '正在检查…',
        theme.colorScheme.surfaceContainerHighest,
        theme.colorScheme.onSurfaceVariant,
      ),
      AppUpdatePhase.available => (
        '发现新版本 ${latest?.tagName ?? ''}',
        theme.colorScheme.primaryContainer,
        theme.colorScheme.onPrimaryContainer,
      ),
      AppUpdatePhase.upToDate => (
        '已是最新版本',
        Colors.green.withValues(alpha: 0.14),
        Colors.green.shade700,
      ),
      AppUpdatePhase.error => (
        '检查失败',
        Colors.orange.withValues(alpha: 0.16),
        Colors.deepOrange,
      ),
      AppUpdatePhase.idle => (
        '点击检查更新',
        theme.colorScheme.surfaceContainerHighest,
        theme.colorScheme.onSurfaceVariant,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AzTheme.floatingCardDecoration(context, radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Row(
              children: [
                Icon(
                  hasUpdate
                      ? Icons.system_update_alt_rounded
                      : Icons.verified_rounded,
                  color: hasUpdate
                      ? theme.colorScheme.primary
                      : theme.colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '软件版本与更新',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: statusFg,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '当前版本：v${update.currentVersion}'
              '${latest != null ? ' · 最新正式版：${latest.tagName}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (update.phase == AppUpdatePhase.error &&
                update.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                update.errorMessage!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.deepOrange,
                ),
              ),
            ],
            if (hasUpdate && latest != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withValues(
                    alpha: 0.35,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      latest.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (latest.notes.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        _summarizeNotes(latest.notes),
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                if (hasUpdate && latest != null) ...[
                  FilledButton.icon(
                    onPressed: () =>
                        _openOrCopy(context, latest.downloadUrl, '新版安装包'),
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: Text('下载 ${latest.tagName}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        _openOrCopy(context, latest.releaseUrl, 'Release 说明'),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: const Text('查看更新说明'),
                  ),
                ],
                OutlinedButton.icon(
                  onPressed: update.phase == AppUpdatePhase.checking
                      ? null
                      : () => ref
                            .read(appUpdateProvider.notifier)
                            .checkForUpdates(),
                  icon: update.phase == AppUpdatePhase.checking
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('检查更新'),
                ),
                if (!hasUpdate)
                  TextButton.icon(
                    onPressed: () =>
                        _openOrCopy(context, kAzReleasesPageUrl, 'GitHub Releases'),
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: const Text('前往 Releases 页面'),
                  ),
              ],
            ),
          ],
        ),
    );
  }
}
