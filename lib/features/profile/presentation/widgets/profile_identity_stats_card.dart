import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/az_theme.dart';
import '../../../../core/design/az_kit.dart';
import '../../../../core/update/app_update_service.dart';
import '../../../../data/db/database_providers.dart';
import '../../../../data/db/user_db.dart';
import '../../providers/profile_providers.dart';

String formatStudyDuration(int totalSeconds) {
  if (totalSeconds <= 0) return '0 分钟';
  final hours = totalSeconds ~/ 3600;
  final mins = (totalSeconds % 3600) ~/ 60;
  if (hours > 0) return '$hours 小时 $mins 分';
  if (mins > 0) return '$mins 分钟';
  return '$totalSeconds 秒';
}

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
                  const AzEyebrow(text: 'AVATAR · 选择跨端同步头像'),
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
    final isDark = AzTheme.isDark(context);
    final hasUpdate = ref.watch(appUpdateProvider).hasUpdate;

    return AzSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _showEditDialog(context, ref),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: avatar.color.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: avatar.color.withValues(alpha: 0.30),
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(avatar.icon, size: 24, color: avatar.color),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      profile.nickname,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: scheme.onSurface,
                      ),
                    ),
                    AzBadge(label: _platformBadge()),
                    AzBadge(
                      label: '目标 ${profile.dailyGoalMinutes} min/天',
                      tone: AzBadgeTone.accent,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  profile.bio.isEmpty ? '从 A 到 Z，每天精听与积累一点点。' : profile.bio,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.8,
                    color: AzTheme.secondaryTextColor(context),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'DEVICE · ${syncMeta?.deviceId ?? '...'}',
                  style: AzTheme.monoMetricStyle(context, fontSize: 10.8),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AzKeycapButton(
            variant: AzButtonVariant.secondary,
            icon: Icons.edit_outlined,
            label: '编辑资料',
            onPressed: () => _showEditDialog(context, ref),
          ),
          const SizedBox(width: 8),
          AzKeycapButton(
            variant: hasUpdate
                ? AzButtonVariant.accent
                : AzButtonVariant.secondary,
            icon: Icons.tune_rounded,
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
    final accent = AzTheme.brandAccent(context);
    final maxBarSec = stats.last7Days.fold<int>(
      dailyGoalMinutes * 60,
      (prev, e) => e.seconds > prev ? e.seconds : prev,
    );

    final metrics = [
      ('连续打卡', '${stats.currentStreakDays}', '天', Icons.bolt_rounded),
      ('累计学习天', '${stats.totalCheckInDays}', '天', Icons.calendar_today_rounded),
      (
        '累计总时长',
        (stats.totalStudySeconds / 60).toStringAsFixed(0),
        'min',
        Icons.timer_outlined,
      ),
      ('已掌握词条', '${stats.masteredWordCount}', '词', Icons.verified_outlined),
    ];

    return AzSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AzEyebrow(text: 'LEARNING ANALYTICS', accentDot: true),
              const Spacer(),
              AzBadge(
                label:
                    '今日 ${formatStudyDuration(stats.todayStudySeconds)} / $dailyGoalMinutes 分钟',
                tone: AzBadgeTone.accent,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < metrics.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AzTheme.elevatedSurfaceColor(context),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AzTheme.subtleBorderColor(context),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(metrics[i].$4, size: 13.5, color: accent),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                metrics[i].$1,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.2,
                                  color: AzTheme.mutedTextColor(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              metrics[i].$2,
                              style: AzTheme.monoMetricStyle(
                                context,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              metrics[i].$3,
                              style: TextStyle(
                                fontSize: 11.5,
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
          if (stats.last7Days.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              decoration: BoxDecoration(
                color: AzTheme.elevatedSurfaceColor(context),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AzTheme.subtleBorderColor(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '近 7 日活跃趋势',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AzTheme.secondaryTextColor(context),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '点击任意模块试听或打卡自动累计',
                        style: TextStyle(
                          fontSize: 10.8,
                          color: AzTheme.mutedTextColor(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 76,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: stats.last7Days.map((pt) {
                        final ratio = maxBarSec > 0
                            ? (pt.seconds / maxBarSec).clamp(0.0, 1.0)
                            : 0.0;
                        final isToday = pt.label == '今天';
                        return Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                pt.seconds > 0
                                    ? '${pt.minutes.toStringAsFixed(0)}m'
                                    : '',
                                style: AzTheme.monoMetricStyle(
                                  context,
                                  fontSize: 9.8,
                                  color: accent,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Container(
                                height: 34,
                                width: 18,
                                alignment: Alignment.bottomCenter,
                                decoration: BoxDecoration(
                                  color: scheme.onSurface.withValues(
                                    alpha: AzTheme.isDark(context)
                                        ? 0.07
                                        : 0.05,
                                  ),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Container(
                                  height: pt.seconds > 0
                                      ? (34 * ratio).clamp(6.0, 34.0)
                                      : 5,
                                  width: 18,
                                  decoration: BoxDecoration(
                                    color: pt.seconds > 0
                                        ? accent
                                        : (isToday
                                              ? accent.withValues(alpha: 0.45)
                                              : AzTheme.strongBorderColor(
                                                  context,
                                                )),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                pt.label,
                                style: AzTheme.monoMetricStyle(
                                  context,
                                  fontSize: 10,
                                  fontWeight: isToday
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isToday
                                      ? accent
                                      : AzTheme.mutedTextColor(context),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
          const AzEyebrow(text: 'KNOWLEDGE VAULT · 收藏与学习资产', accentDot: true),
          const SizedBox(height: 10),
          AzSettingRow(
            icon: Icons.style_outlined,
            title: '我的生词本',
            subtitle:
                '收藏 ${stats.favoriteWordCount} · 学习中 ${stats.learningWordCount} · 已掌握 ${stats.masteredWordCount}',
            trailing: AzBadge(label: '${stats.favoriteWordCount}'),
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
            icon: Icons.translate_rounded,
            title: '收藏的金句与精译',
            subtitle: '跨端句子本已收录 ${stats.favoriteSentenceCount} 句',
            trailing: AzBadge(label: '${stats.favoriteSentenceCount}'),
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
            icon: Icons.bookmark_border_rounded,
            title: '收藏的名篇、语法与专栏进度',
            subtitle: '已收藏 ${stats.bookmarkedContentCount} 项专题记录',
            trailing: AzBadge(label: '${stats.bookmarkedContentCount}'),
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
            icon: Icons.history_rounded,
            title: '最近学习流水',
            subtitle: '累计 ${stats.totalLogCount} 条有效学习与试听事件',
            trailing: AzBadge(label: '${stats.totalLogCount}'),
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
