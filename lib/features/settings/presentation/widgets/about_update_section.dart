import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/az_theme.dart';
import '../../../../core/design/az_kit.dart';
import '../../../../core/update/app_update_service.dart';

/// 设置分组 6：关于与更新（更新入口置于本分组最顶部，支持应用内流式下载、取消、SHA-256 校验与自动安装）
class SettingsAboutUpdateSection extends ConsumerWidget {
  const SettingsAboutUpdateSection({super.key});

  String _formatCheckedTime(DateTime? dt) {
    if (dt == null) return '尚未检查';
    final local = dt.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
  }

  String _formatSize(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  String _summarizeNotes(String raw) {
    final lines = raw
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty && !l.startsWith('---'))
        .take(5)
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
        content: Text(opened ? '已在浏览器打开$label' : '已复制$label链接：$url'),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateProvider);
    final notifier = ref.read(appUpdateProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);
    final latest = update.latest;
    final hasUpdate = update.hasUpdate;

    final currentVerDisplay = update.currentVersion.isEmpty
        ? '读取中…'
        : 'v${update.currentVersion}'
              '${update.currentBuildNumber.isNotEmpty ? ' (+${update.currentBuildNumber})' : ''}';
    final latestVerDisplay = latest != null
        ? latest.tagName
        : (update.phase == AppUpdatePhase.upToDate &&
                  update.currentVersion.isNotEmpty
              ? 'v${update.currentVersion}'
              : '待检查');

    final (String badgeText, AzBadgeTone badgeTone) = switch (update.phase) {
      AppUpdatePhase.checking => ('正在检查…', AzBadgeTone.neutral),
      AppUpdatePhase.downloading => ('正在下载更新…', AzBadgeTone.accent),
      AppUpdatePhase.verifying => ('正在校验 SHA-256…', AzBadgeTone.accent),
      AppUpdatePhase.installerLaunched => ('已拉起安装程序', AzBadgeTone.accent),
      AppUpdatePhase.permissionRequired => ('待授予安装权限', AzBadgeTone.amber),
      AppUpdatePhase.available => (
        '发现新版本 ${latest?.tagName ?? ''}',
        AzBadgeTone.accent,
      ),
      AppUpdatePhase.upToDate => ('已是最新版', AzBadgeTone.accent),
      AppUpdatePhase.error => ('操作异常', AzBadgeTone.amber),
      AppUpdatePhase.idle => ('就绪', AzBadgeTone.neutral),
    };

    final isBusyTransfer =
        update.phase == AppUpdatePhase.downloading ||
        update.phase == AppUpdatePhase.verifying;

    return AzSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. 分组顶部：软件更新标题与实时状态徽章
          Row(
            children: [
              const AzEyebrow(
                text: '06 · 关于与更新 (ABOUT & IN-APP UPDATE)',
                accentDot: true,
              ),
              const Spacer(),
              AzBadge(label: badgeText, tone: badgeTone),
            ],
          ),
          const SizedBox(height: 12),

          // 2. 当前版本 / 最新版本 / 上次检查时间 三栏信息带
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: AzTheme.elevatedSurfaceColor(context),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AzTheme.subtleBorderColor(context)),
            ),
            child: Wrap(
              spacing: 24,
              runSpacing: 8,
              children: [
                _VersionMetaCell(label: '当前版本', value: currentVerDisplay),
                _VersionMetaCell(
                  label: '最新版本',
                  value: latestVerDisplay,
                  highlight: hasUpdate,
                ),
                _VersionMetaCell(
                  label: '上次检查时间',
                  value: _formatCheckedTime(update.checkedAt),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // 3. 「启动时自动检查更新」本地偏好开关（默认开启）
          AzSettingRow(
            icon: Icons.autorenew_rounded,
            title: '启动时自动检查更新',
            subtitle: '开启后每次启动静默查询 GitHub 最新正式版，有新版时显示导航角标',
            trailing: Switch(
              value: update.autoCheckOnStartup,
              activeThumbColor: accent,
              onChanged: notifier.setAutoCheckOnStartup,
            ),
          ),

          // 4. 发现新版本详情面板 & 应用内下载进度条 / 校验状态
          if (hasUpdate && latest != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AzTheme.brandSoft(context).withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: accent.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          latest.title,
                          style: TextStyle(
                            fontSize: 13.8,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      if (latest.assetName.isNotEmpty)
                        AzBadge(
                          label: latest.assetName,
                          tone: AzBadgeTone.accent,
                        ),
                    ],
                  ),
                  if (latest.notes.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      _summarizeNotes(latest.notes),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: AzTheme.secondaryTextColor(context),
                      ),
                    ),
                  ],

                  // 应用内流式下载进度条 + 已下载/总大小 + 取消
                  if (update.phase == AppUpdatePhase.downloading ||
                      update.phase == AppUpdatePhase.verifying) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        minHeight: 7,
                        value: update.phase == AppUpdatePhase.verifying
                            ? null
                            : update.downloadProgress,
                        backgroundColor: AzTheme.cardSurfaceColor(context),
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            update.phase == AppUpdatePhase.verifying
                                ? (update.statusMessage ??
                                      '正在比对 SHA256SUMS.txt 校验完整性…')
                                : '已下载 ${_formatSize(update.downloadedBytes)}'
                                      '${update.totalBytes > 0 ? ' / ${_formatSize(update.totalBytes)} (${((update.downloadProgress ?? 0) * 100).toStringAsFixed(0)}%)' : ''}',
                            style: AzTheme.monoMetricStyle(
                              context,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        if (update.phase == AppUpdatePhase.downloading)
                          AzKeycapButton(
                            compact: true,
                            variant: AzButtonVariant.danger,
                            icon: Icons.close_rounded,
                            label: '取消下载',
                            onPressed: notifier.cancelDownload,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],

          // 5. 状态成功提示（校验通过拉起安装 / 取消提示 / 授权提示）
          if (update.statusMessage != null &&
              update.phase != AppUpdatePhase.downloading &&
              update.phase != AppUpdatePhase.verifying) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AzTheme.brandSoft(context),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: accent.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Icon(Icons.verified_rounded, size: 16, color: accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${update.statusMessage!}'
                      '${update.verifiedSha256 != null ? ' (SHA-256: ${update.verifiedSha256!.substring(0, 12)}…)' : ''}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // 6. 明确错误提示（下载中断 / SHA-256 校验失败 / 网络错误）
          if (update.errorMessage != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AzTheme.dangerRed.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: AzTheme.dangerRed.withValues(alpha: 0.32),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 16,
                    color: AzTheme.dangerRed,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      update.errorMessage!,
                      style: const TextStyle(
                        fontSize: 12.2,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                        color: AzTheme.dangerRed,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // 7. 操作按钮组（应用内下载更新 / 重试 / 检查更新 / 发行说明）
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (hasUpdate && latest != null && !isBusyTransfer)
                AzKeycapButton(
                  variant: AzButtonVariant.primary,
                  icon: update.phase == AppUpdatePhase.error
                      ? Icons.replay_rounded
                      : (update.phase == AppUpdatePhase.installerLaunched
                            ? Icons.install_desktop_rounded
                            : Icons.download_rounded),
                  label: switch (update.phase) {
                    AppUpdatePhase.error => '重试下载更新',
                    AppUpdatePhase.permissionRequired => '继续安装 (${latest.tagName})',
                    AppUpdatePhase.installerLaunched => '重新启动安装程序',
                    _ => '下载更新 (${latest.tagName})',
                  },
                  onPressed: notifier.downloadAndInstallUpdate,
                ),
              AzKeycapButton(
                variant: hasUpdate
                    ? AzButtonVariant.secondary
                    : AzButtonVariant.primary,
                icon: Icons.refresh_rounded,
                label: '检查更新',
                loading: update.phase == AppUpdatePhase.checking,
                onPressed: isBusyTransfer
                    ? null
                    : () => notifier.checkForUpdates(),
              ),
              if (latest != null)
                AzKeycapButton(
                  variant: AzButtonVariant.secondary,
                  icon: Icons.notes_rounded,
                  label: '查看发行说明',
                  onPressed: () =>
                      _openOrCopy(context, latest.releaseUrl, 'Release 发行说明'),
                ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1),
          ),

          // 8. 关于 AZ 软件与开源信息
          AzSettingRow(
            icon: Icons.info_outline_rounded,
            title: 'AZ 英语学习 (AZ English Learning Studio)',
            subtitle:
                '一套代码原生支持 Windows 与 Android · 双 SQLite 物理隔离架构 · MIT 开源许可',
            trailing: AzKeycapButton(
              compact: true,
              variant: AzButtonVariant.secondary,
              icon: Icons.open_in_new_rounded,
              label: 'GitHub 仓库',
              onPressed: () => _openOrCopy(
                context,
                'https://github.com/$kAzGithubRepo',
                'GitHub 开源仓库',
              ),
            ),
          ),
          AzSettingRow(
            icon: Icons.bug_report_outlined,
            title: '问题反馈与历史版本',
            subtitle: '提交 Bug 报告、功能建议或查阅全部历史版本归档',
            trailing: AzKeycapButton(
              compact: true,
              variant: AzButtonVariant.ghost,
              icon: Icons.open_in_new_rounded,
              label: 'Releases',
              onPressed: () =>
                  _openOrCopy(context, kAzReleasesPageUrl, 'GitHub Releases'),
            ),
          ),
        ],
      ),
    );
  }
}

class _VersionMetaCell extends StatelessWidget {
  const _VersionMetaCell({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: AzTheme.mutedTextColor(context),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AzTheme.monoMetricStyle(
            context,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: highlight
                ? AzTheme.brandAccent(context)
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
