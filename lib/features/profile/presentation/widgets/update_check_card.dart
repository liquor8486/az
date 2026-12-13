import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/az_theme.dart';
import '../../../../core/design/az_kit.dart';
import '../../../../core/update/app_update_service.dart';

/// 个人中心「软件版本与更新」卡片：统一采用精密切割面板与键帽操作组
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

  Future<void> _openOrCopy(
    BuildContext context,
    String url,
    String label,
  ) async {
    final opened = await AppUpdateService.openExternalUrl(url);
    if (!opened) {
      await Clipboard.setData(ClipboardData(text: url));
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(opened ? '已在浏览器打开$label' : '已复制$label链接到剪贴板：$url'),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateProvider);
    final hasUpdate = update.hasUpdate;
    final latest = update.latest;

    final (String statusText, AzBadgeTone tone) = switch (update.phase) {
      AppUpdatePhase.checking => ('检查中…', AzBadgeTone.neutral),
      AppUpdatePhase.available => (
        '新版本 ${latest?.tagName ?? ''}',
        AzBadgeTone.accent,
      ),
      AppUpdatePhase.upToDate => ('已是最新版', AzBadgeTone.accent),
      AppUpdatePhase.error => ('检查失败', AzBadgeTone.amber),
      AppUpdatePhase.idle => ('就绪', AzBadgeTone.neutral),
    };

    return AzSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AzEyebrow(
                text: 'SOFTWARE UPDATE · 版本与发行版',
                accentDot: true,
              ),
              const Spacer(),
              AzBadge(label: statusText, tone: tone),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '当前版本 v${update.currentVersion}'
            '${latest != null ? '  ·  GitHub 最新正式版 ${latest.tagName}' : ''}',
            style: AzTheme.monoMetricStyle(
              context,
              fontSize: 11.8,
              color: AzTheme.secondaryTextColor(context),
            ),
          ),
          if (update.phase == AppUpdatePhase.error &&
              update.errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              update.errorMessage!,
              style: const TextStyle(fontSize: 12, color: AzTheme.warmAmber),
            ),
          ],
          if (hasUpdate && latest != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AzTheme.brandSoft(context),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AzTheme.brandAccent(context).withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    latest.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (latest.notes.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      _summarizeNotes(latest.notes),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: AzTheme.secondaryTextColor(context),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (hasUpdate && latest != null) ...[
                AzKeycapButton(
                  variant: AzButtonVariant.primary,
                  icon: Icons.download_rounded,
                  label: '下载 ${latest.tagName}',
                  onPressed: () =>
                      _openOrCopy(context, latest.downloadUrl, '新版安装包'),
                ),
                AzKeycapButton(
                  variant: AzButtonVariant.secondary,
                  icon: Icons.open_in_new_rounded,
                  label: '发行说明',
                  onPressed: () =>
                      _openOrCopy(context, latest.releaseUrl, 'Release 说明'),
                ),
              ],
              AzKeycapButton(
                variant: AzButtonVariant.secondary,
                icon: Icons.refresh_rounded,
                label: '检查更新',
                loading: update.phase == AppUpdatePhase.checking,
                onPressed: () =>
                    ref.read(appUpdateProvider.notifier).checkForUpdates(),
              ),
              if (!hasUpdate)
                AzKeycapButton(
                  variant: AzButtonVariant.ghost,
                  icon: Icons.open_in_new_rounded,
                  label: 'GitHub Releases',
                  onPressed: () => _openOrCopy(
                    context,
                    kAzReleasesPageUrl,
                    'GitHub Releases',
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
