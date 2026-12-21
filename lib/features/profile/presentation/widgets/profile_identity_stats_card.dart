import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/az_theme.dart';
import '../../../../core/design/az_kit.dart';
import '../../../../core/study/study_session_timer.dart';
import '../../../../core/update/app_update_service.dart';
import '../../../../data/db/database_providers.dart';
import '../../../../data/db/user_db.dart';
import '../../providers/profile_providers.dart';
import 'monthly_checkin_calendar.dart';

String formatStudyDuration(int totalSeconds) =>
    formatStudyDurationFull(totalSeconds);

String formatSyncTimestamp(int? ms) {
  if (ms == null || ms <= 0) return '暂无记录';
  final dt = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
}

/// 顶部身份名片卡 + 学习统计看板 + 收藏资产抽屉入口
class ProfileIdentityBanner extends ConsumerWidget {
  const ProfileIdentityBanner({
    super.key,
    required this.profile,
    required this.syncMeta,
  });

  final UserProfile profile;
  final LocalSyncMetaInfo? syncMeta;

  String _platformBadge() {
    if (Platform.isWindows) return 'WINDOWS X64';
    if (Platform.isAndroid) return 'ANDROID';
    return Platform.operatingSystem.toUpperCase();
  }

  Future<void> _showEditDialog(BuildContext context, WidgetRef ref) async {
    final nickCtrl = TextEditingController(text: profile.nickname);
    final bioCtrl = TextEditingController(text: profile.bio);
    var selectedAvatar = profile.avatarValue;
    var goalMinutes = profile.dailyGoalMinutes.clamp(5, 180);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text(
            '编辑个人资料',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AzEyebrow(text: '选择头像'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: azPresetAvatars.map((opt) {
                      final isSel = opt.id == selectedAvatar;
                      return GestureDetector(
                        onTap: () =>
                            setDialogState(() => selectedAvatar = opt.id),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: opt.color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSel
                                    ? opt.color
                                    : AzTheme.subtleBorderColor(ctx),
                                width: isSel ? 2 : 1,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Icon(opt.icon, color: opt.color, size: 20),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nickCtrl,
                    decoration: const InputDecoration(labelText: '学习昵称'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: bioCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: '个性签名'),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '每日学习目标：$goalMinutes 分钟',
                    style: const TextStyle(
                      fontSize: 12.8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Slider(
                    value: goalMinutes.toDouble(),
                    min: 5,
                    max: 120,
                    divisions: 23,
                    onChanged: (v) =>
                        setDialogState(() => goalMinutes = v.round()),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            AzKeycapButton(
              variant: AzButtonVariant.ghost,
              label: '取消',
              onPressed: () => Navigator.of(ctx).pop(false),
            ),
            AzKeycapButton(
              variant: AzButtonVariant.primary,
              label: '保存更改',
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      final cleanNick = nickCtrl.text.trim();
      await ref
          .read(userDbProvider)
          .updateProfile(
            nickname: cleanNick.isEmpty ? 'AZ Learner' : cleanNick,
            avatarType: 'preset',
            avatarValue: selectedAvatar,
            bio: bioCtrl.text.trim(),
            dailyGoalMinutes: goalMinutes,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('个人资料已保存')));
      }
    }
    nickCtrl.dispose();
    bioCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avatar = resolvePresetAvatar(profile.avatarValue);
    final scheme = Theme.of(context).colorScheme;
    final hasUpdate = ref.watch(appUpdateProvider).hasUpdate;

    return AzSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _showEditDialog(context, ref),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AzTheme.elevatedSurfaceColor(context),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  avatar.icon,
                  size: 22,
                  color: AzTheme.brandAccent(context),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      profile.nickname,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: scheme.onSurface,
                      ),
                    ),
                    Text(
                      '${_platformBadge()} · 每日目标 ${profile.dailyGoalMinutes} 分钟',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AzTheme.mutedTextColor(context),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  profile.bio.isEmpty ? '从 A 到 Z，每天精听与积累一点点。' : profile.bio,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: AzTheme.secondaryTextColor(context),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '设备标识 · ${syncMeta?.deviceId ?? '...'}',
                  style: AzTheme.monoMetricStyle(context, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AzKeycapButton(
            variant: AzButtonVariant.secondary,
            label: '编辑资料',
            onPressed: () => _showEditDialog(context, ref),
          ),
          const SizedBox(width: 6),
          AzKeycapButton(
            variant: hasUpdate
                ? AzButtonVariant.primary
                : AzButtonVariant.secondary,
            label: hasUpdate ? '设置 · 有新版' : '设置',
            onPressed: () => context.go('/settings'),
          ),
        ],
      ),
    );
  }
}

class ProfileAnalyticsCard extends StatelessWidget {
  const ProfileAnalyticsCard({
    super.key,
    required this.stats,
    required this.dailyGoalMinutes,
  });

  final UserLearningStats stats;
  final int dailyGoalMinutes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final totalDur = formatStudyDurationParts(stats.totalStudySeconds);
    final todayDur = formatStudyDurationParts(stats.todayStudySeconds);

    // 与今日页完全同源的核心指标：连续打卡、累计单词数、累计时长、今日时长
    final metrics = [
      ('连续打卡', '${stats.currentStreakDays}', '天', Icons.bolt_rounded),
      (
        '累计单词',
        '${stats.totalLearnedWordCount}',
        '词',
        Icons.auto_stories_outlined,
      ),
      ('累计时长', totalDur.value, totalDur.unit, Icons.timer_outlined),
      ('今日时长', todayDur.value, todayDur.unit, Icons.today_rounded),
    ];

    return AzSurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '学习统计',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                stats.todayCheckedIn
                    ? '今日已自动打卡'
                    : '今日目标 $dailyGoalMinutes 分钟',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: stats.todayCheckedIn
                      ? AzTheme.successColor(context)
                      : AzTheme.secondaryTextColor(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              children: [
                for (var i = 0; i < metrics.length; i++) ...[
                  if (i > 0)
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      indent: 4,
                      endIndent: 4,
                      color: AzTheme.subtleBorderColor(context),
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            metrics[i].$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: AzTheme.mutedTextColor(context),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                metrics[i].$2,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.4,
                                  color: scheme.onSurface,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                metrics[i].$3,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AzTheme.mutedTextColor(context),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          // 当月学习日历（只显示当月、月度汇总，不按周拆）
          MonthlyCheckInCalendar(stats: stats),
        ],
      ),
    );
  }
}

class ProfileCollectionsCard extends ConsumerWidget {
  const ProfileCollectionsCard({super.key, required this.stats});

  final UserLearningStats stats;

  Future<void> _openSheet(
    BuildContext context, {
    required String title,
    required Widget body,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(ctx).height * 0.58,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AzSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AzEyebrow(text: '收藏与学习资产', accentDot: true),
          const SizedBox(height: 10),
          AzSettingRow(
            title: '我的生词本',
            subtitle:
                '收藏 ${stats.favoriteWordCount} · 学习中 ${stats.learningWordCount} · 已掌握 ${stats.masteredWordCount}',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${stats.favoriteWordCount}',
                  style: TextStyle(
                    fontSize: 14,
                    color: AzTheme.secondaryTextColor(context),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '›',
                  style: TextStyle(
                    fontSize: 18,
                    height: 1,
                    color: AzTheme.mutedTextColor(context),
                  ),
                ),
              ],
            ),
            onTap: () => _openSheet(
              context,
              title: '我的生词本',
              body: Consumer(
                builder: (ctx, r, _) => r.watch(favoriteWordsProvider).when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('$e')),
                  data: (items) => items.isEmpty
                      ? const Center(child: Text('暂无收藏生词，在首页今日词卡点击星标即可同步'))
                      : ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (_, i) => AzSettingRow(
                            title: items[i].wordKey,
                            subtitle:
                                '状态：${items[i].status} · 熟悉度 ${items[i].familiarity}/5',
                          ),
                        ),
                ),
              ),
            ),
          ),
          const Divider(height: 4),
          AzSettingRow(
            title: '收藏的金句与精译',
            subtitle: '跨端句子本已收录 ${stats.favoriteSentenceCount} 句',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${stats.favoriteSentenceCount}',
                  style: TextStyle(
                    fontSize: 14,
                    color: AzTheme.secondaryTextColor(context),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '›',
                  style: TextStyle(
                    fontSize: 18,
                    height: 1,
                    color: AzTheme.mutedTextColor(context),
                  ),
                ),
              ],
            ),
            onTap: () => _openSheet(
              context,
              title: '收藏的金句与精译',
              body: Consumer(
                builder: (ctx, r, _) => r.watch(favoriteSentencesProvider).when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('$e')),
                  data: (items) => items.isEmpty
                      ? const Center(child: Text('暂无收藏句子'))
                      : ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (_, i) => AzSettingRow(
                            title: items[i].sourceText,
                            subtitle: items[i].targetText,
                          ),
                        ),
                ),
              ),
            ),
          ),
          const Divider(height: 4),
          AzSettingRow(
            title: '收藏的名篇、语法与专栏进度',
            subtitle: '已收藏 ${stats.bookmarkedContentCount} 项专题记录',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${stats.bookmarkedContentCount}',
                  style: TextStyle(
                    fontSize: 14,
                    color: AzTheme.secondaryTextColor(context),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '›',
                  style: TextStyle(
                    fontSize: 18,
                    height: 1,
                    color: AzTheme.mutedTextColor(context),
                  ),
                ),
              ],
            ),
            onTap: () => _openSheet(
              context,
              title: '收藏的专题与断点进度',
              body: Consumer(
                builder: (ctx, r, _) => r.watch(bookmarkedStatesProvider).when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('$e')),
                  data: (items) => items.isEmpty
                      ? const Center(child: Text('暂无收藏专题'))
                      : ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (_, i) => AzSettingRow(
                            title:
                                '[${items[i].moduleType}] ${items[i].targetId}',
                            subtitle:
                                '完成度 ${(items[i].scrollProgress * 100).toStringAsFixed(0)}% · 倍速 ${items[i].lastPlaybackRate.toStringAsFixed(2)}x',
                          ),
                        ),
                ),
              ),
            ),
          ),
          const Divider(height: 4),
          AzSettingRow(
            title: '最近学习流水',
            subtitle: '累计 ${stats.totalLogCount} 条有效学习与试听事件',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${stats.totalLogCount}',
                  style: TextStyle(
                    fontSize: 14,
                    color: AzTheme.secondaryTextColor(context),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '›',
                  style: TextStyle(
                    fontSize: 18,
                    height: 1,
                    color: AzTheme.mutedTextColor(context),
                  ),
                ),
              ],
            ),
            onTap: () => _openSheet(
              context,
              title: '最近学习流水',
              body: Consumer(
                builder: (ctx, r, _) => r.watch(recentLearningLogsProvider).when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('$e')),
                  data: (items) => items.isEmpty
                      ? const Center(child: Text('暂无学习记录'))
                      : ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (_, i) => AzSettingRow(
                            title:
                                '${items[i].moduleType} · ${items[i].action} (${items[i].targetId})',
                            subtitle:
                                '${formatSyncTimestamp(items[i].createdAt)} · ${formatStudyDuration(items[i].durationSec)} · ${items[i].playbackRate.toStringAsFixed(2)}x',
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
