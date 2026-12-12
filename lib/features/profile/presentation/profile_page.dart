import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/audio/az_audio_controller.dart';
import '../../../core/config/env_config.dart';
import '../../../core/sync/user_sync_engine.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../core/tts/edge_tts_client.dart';
import '../../../data/db/database_providers.dart';
import '../../../data/db/user_db.dart';
import '../providers/profile_providers.dart';
import 'widgets/update_check_card.dart';

/// 个人中心（整合个人资料、学习统计、收藏与记录入口、偏好设置、PC/Android 跨端备份互通）
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _apiKeyController = TextEditingController();
  final _baseUrlController = TextEditingController();
  final _modelController = TextEditingController();

  int _cacheBytes = 0;
  bool _isBusySync = false;

  @override
  void initState() {
    super.initState();
    _refreshCacheSize();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _baseUrlController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  Future<void> _refreshCacheSize() async {
    final size = await ref.read(azTtsServiceProvider).getCacheSizeBytes();
    if (mounted) setState(() => _cacheBytes = size);
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  String _formatDuration(int totalSeconds) {
    if (totalSeconds <= 0) return '0 分钟';
    final hours = totalSeconds ~/ 3600;
    final mins = (totalSeconds % 3600) ~/ 60;
    if (hours > 0) return '$hours 小时 $mins 分';
    if (mins > 0) return '$mins 分钟';
    return '$totalSeconds 秒';
  }

  String _formatTimestamp(int? ms) {
    if (ms == null || ms <= 0) return '暂无记录';
    final dt = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} '
        '${two(dt.hour)}:${two(dt.minute)}';
  }

  String _platformLabel() {
    if (Platform.isWindows) return 'Windows PC';
    if (Platform.isAndroid) return 'Android';
    return Platform.operatingSystem;
  }

  ThemeMode _parseThemeMode(String raw) {
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  // --- 个人资料编辑对话框 ---
  Future<void> _showEditProfileDialog(UserProfile profile) async {
    final nickCtrl = TextEditingController(text: profile.nickname);
    final bioCtrl = TextEditingController(text: profile.bio);
    var selectedAvatar = profile.avatarValue;
    var goalMinutes = profile.dailyGoalMinutes.clamp(5, 180);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('编辑个人资料'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '选择头像（可跨端同步）',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: azPresetAvatars.map((opt) {
                      final isSel = opt.id == selectedAvatar;
                      return InkWell(
                        borderRadius: BorderRadius.circular(28),
                        onTap: () =>
                            setDialogState(() => selectedAvatar = opt.id),
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSel
                                  ? Theme.of(ctx).colorScheme.primary
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: opt.color.withValues(alpha: 0.16),
                            child: Icon(opt.icon, color: opt.color),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nickCtrl,
                    decoration: const InputDecoration(labelText: '昵称'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: bioCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: '学习签名'),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '每日学习目标：$goalMinutes 分钟',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Slider(
                    value: goalMinutes.toDouble(),
                    min: 5,
                    max: 120,
                    divisions: 23,
                    label: '$goalMinutes 分钟',
                    onChanged: (v) =>
                        setDialogState(() => goalMinutes = v.round()),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('保存'),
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
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('个人资料已更新')));
      }
    }

    nickCtrl.dispose();
    bioCtrl.dispose();
  }

  // --- 导出学习备份 (.azbackup.json) ---
  Future<void> _exportBackup() async {
    setState(() => _isBusySync = true);
    try {
      final engine = ref.read(userSyncEngineProvider);
      final jsonStr = await engine.exportBackupJson();
      final bytes = Uint8List.fromList(utf8.encode(jsonStr));

      final now = DateTime.now();
      String two(int n) => n.toString().padLeft(2, '0');
      final suggestedName =
          'AZ-backup-${now.year}${two(now.month)}${two(now.day)}-${two(now.hour)}${two(now.minute)}.azbackup.json';

      final savedUri = await FilePicker.saveFile(
        dialogTitle: '保存 AZ 学习数据备份（不含任何 API Key）',
        fileName: suggestedName,
        bytes: bytes,
        mimeType: 'application/json',
      );

      if (savedUri != null) {
        final displayPath = savedUri.scheme == 'file'
            ? savedUri.toFilePath()
            : savedUri.toString();
        ref.invalidate(localSyncMetaProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('导出成功（不含 API Key）：$displayPath'),
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('导出失败：$e')));
      }
    } finally {
      if (mounted) setState(() => _isBusySync = false);
    }
  }

  // --- 导入备份并智能 LWW 合并 ---
  Future<void> _importBackup() async {
    setState(() => _isBusySync = true);
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: '选择 AZ 备份文件 (.azbackup.json)',
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );

      if (file == null) return;

      final bytes = await file.xFile.readAsBytes();
      final rawJson = utf8.decode(bytes);

      final engine = ref.read(userSyncEngineProvider);
      final preview = await engine.previewImport(rawJson);

      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('确认导入并智能合并'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '来源设备：${preview.sourcePlatform} (${preview.sourceDeviceId})\n'
                  '导出时间：${_formatTimestamp(preview.exportedAtMs)}\n'
                  '合并策略：按 UTC 时间戳（新者胜出），绝不覆盖较新的本地记录，绝不修改本机 DeepSeek Key。',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                _mergePreviewRow('个人资料与偏好', preview.profileStats),
                _mergePreviewRow('单词掌握进度', preview.wordProgressStats),
                _mergePreviewRow('句子翻译与收藏', preview.sentenceStats),
                _mergePreviewRow('学习打卡流水', preview.learningLogStats),
                _mergePreviewRow('阅读/续听进度', preview.progressStateStats),
                const Divider(height: 20),
                Text(
                  '合计：新增 ${preview.totalInserted} 条 · 更新 ${preview.totalUpdated} 条 · 保留本地 ${preview.totalSkipped} 条',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('确认合并'),
            ),
          ],
        ),
      );

      if (confirmed != true) return;

      final result = await engine.applyImport(rawJson);
      ref.invalidate(localSyncMetaProvider);

      // 若备份中的个人资料较新，立即把主题与默认倍速同步到当前运行状态
      if (result.profileChanged) {
        final updatedProfile = await ref
            .read(userDbProvider)
            .getOrCreateProfile();
        await ref
            .read(themeModeProvider.notifier)
            .setThemeMode(_parseThemeMode(updatedProfile.themeMode));
        await ref
            .read(azAudioProvider.notifier)
            .applyProfileRates(
              defaultRate: updatedProfile.defaultPlaybackRate,
              slowRate: updatedProfile.slowModeRate,
            );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '合并完成：新增 ${result.totalInserted} 条、更新 ${result.totalUpdated} 条、跳过旧记录 ${result.totalSkipped} 条',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('导入失败：$e')));
      }
    } finally {
      if (mounted) setState(() => _isBusySync = false);
    }
  }

  Widget _mergePreviewRow(String label, TableMergeStats stats) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            '+${stats.inserted} / 更新 ${stats.updated} / 跳过 ${stats.skipped}',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // --- 查看收藏/记录明细弹窗 ---
  Future<void> _showRecordsSheet({
    required String title,
    required Widget body,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(ctx).height * 0.62,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text(
                  title,
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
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
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);
    final statsAsync = ref.watch(userLearningStatsProvider);
    final syncMetaAsync = ref.watch(localSyncMetaProvider);
    final envAsync = ref.watch(envConfigProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载个人中心失败：$e')),
        data: (profile) {
          final stats = statsAsync.asData?.value ?? UserLearningStats.empty;
          final syncMeta = syncMetaAsync.asData?.value;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 12, 28, 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. 顶部个人资料卡
                    _buildProfileHeaderCard(context, profile, syncMeta),
                    const SizedBox(height: 18),

                    // 2. 桌面端双栏 Bento 布局（左学习看板 + 右收藏记录；下偏好设置 + 跨端同步与更新）
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth >= 860) {
                          return Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 7,
                                    child: _buildStatsCard(
                                      context,
                                      stats,
                                      profile.dailyGoalMinutes,
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  Expanded(
                                    flex: 5,
                                    child: _buildCollectionsCard(
                                      context,
                                      stats,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      children: [
                                        _buildPreferencesCard(context, profile),
                                        const SizedBox(height: 18),
                                        _buildLocalDeepSeekCard(
                                          context,
                                          envAsync,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        _buildDataManagementCard(
                                          context,
                                          syncMeta,
                                          theme,
                                        ),
                                        const SizedBox(height: 18),
                                        const UpdateCheckCard(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildStatsCard(
                              context,
                              stats,
                              profile.dailyGoalMinutes,
                            ),
                            const SizedBox(height: 18),
                            _buildCollectionsCard(context, stats),
                            const SizedBox(height: 18),
                            _buildPreferencesCard(context, profile),
                            const SizedBox(height: 18),
                            _buildLocalDeepSeekCard(context, envAsync),
                            const SizedBox(height: 18),
                            _buildDataManagementCard(context, syncMeta, theme),
                            const SizedBox(height: 18),
                            const UpdateCheckCard(),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeaderCard(
    BuildContext context,
    UserProfile profile,
    LocalSyncMetaInfo? syncMeta,
  ) {
    final avatar = resolvePresetAvatar(profile.avatarValue);
    final theme = Theme.of(context);
    final isDark = AzTheme.isDark(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AzTheme.floatingCardDecoration(context, radius: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(40),
            onTap: () => _showEditProfileDialog(profile),
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: avatar.color.withValues(alpha: isDark ? 0.22 : 0.12),
              ),
              alignment: Alignment.center,
              child: Icon(avatar.icon, size: 32, color: avatar.color),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      profile.nickname,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AzTheme.elevatedSurfaceColor(context),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _platformLabel(),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  profile.bio.isEmpty ? '从 A 到 Z，每天进步一点点。' : profile.bio,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    Text(
                      '每日目标：${profile.dailyGoalMinutes} 分钟',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '设备 ID：${syncMeta?.deviceId ?? '...'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: () => _showEditProfileDialog(profile),
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text('编辑资料'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(
    BuildContext context,
    UserLearningStats stats,
    int dailyGoalMinutes,
  ) {
    final theme = Theme.of(context);
    final maxBarSeconds = stats.last7Days.fold<int>(
      dailyGoalMinutes * 60,
      (prev, e) => e.seconds > prev ? e.seconds : prev,
    );

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AzTheme.floatingCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Row(
              children: [
                Icon(Icons.insights_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '学习统计看板',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '今日：${_formatDuration(stats.todayStudySeconds)} / $dailyGoalMinutes 分钟',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 680 ? 4 : 2;
                final metrics = [
                  (
                    '连续打卡',
                    '${stats.currentStreakDays} 天',
                    Icons.local_fire_department_rounded,
                    Colors.deepOrange,
                  ),
                  (
                    '累计打卡',
                    '${stats.totalCheckInDays} 天',
                    Icons.calendar_month_rounded,
                    theme.colorScheme.primary,
                  ),
                  (
                    '累计学习时长',
                    _formatDuration(stats.totalStudySeconds),
                    Icons.timer_rounded,
                    AzTheme.slowModeAccent,
                  ),
                  (
                    '已掌握单词',
                    '${stats.masteredWordCount} 词',
                    Icons.verified_rounded,
                    Colors.green,
                  ),
                ];
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: cols == 4 ? 2.1 : 2.2,
                  ),
                  itemCount: metrics.length,
                  itemBuilder: (ctx, i) {
                    final (label, val, icon, color) = metrics[i];
                    final isDark = AzTheme.isDark(ctx);
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AzTheme.elevatedSurfaceColor(ctx),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: color.withValues(
                                alpha: isDark ? 0.20 : 0.12,
                              ),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            alignment: Alignment.center,
                            child: Icon(icon, color: color, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  val,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  label,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 12,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            if (stats.last7Days.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                '近 7 天学习活跃趋势',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                decoration: BoxDecoration(
                  color: AzTheme.elevatedSurfaceColor(context),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SizedBox(
                  height: 92,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: stats.last7Days.map((pt) {
                      final ratio = maxBarSeconds > 0
                          ? (pt.seconds / maxBarSeconds).clamp(0.0, 1.0)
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
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: 48,
                              width: 22,
                              alignment: Alignment.bottomCenter,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: AzTheme.isDark(context) ? 0.07 : 0.05,
                                ),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 240),
                                height: pt.seconds > 0
                                    ? (48 * ratio).clamp(8.0, 48.0)
                                    : 6,
                                width: 22,
                                decoration: BoxDecoration(
                                  color: pt.seconds > 0
                                      ? theme.colorScheme.primary
                                      : (isToday
                                            ? theme.colorScheme.primary
                                                  .withValues(alpha: 0.45)
                                            : theme
                                                  .colorScheme
                                                  .onSurfaceVariant
                                                  .withValues(alpha: 0.22)),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              pt.label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: isToday
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isToday
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
  }

  Widget _buildCollectionsCard(BuildContext context, UserLearningStats stats) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AzTheme.floatingCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Row(
              children: [
                Icon(Icons.bookmarks_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '我的收藏与学习记录',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.style_rounded),
              title: const Text('我的生词本'),
              subtitle: Text(
                '收藏 ${stats.favoriteWordCount} 词 · 学习中 ${stats.learningWordCount} 词 · 已掌握 ${stats.masteredWordCount} 词',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showRecordsSheet(
                title: '我的生词本',
                body: Consumer(
                  builder: (ctx, ref, _) {
                    final listAsync = ref.watch(favoriteWordsProvider);
                    return listAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(child: Text('$e')),
                      data: (items) => items.isEmpty
                          ? const Center(child: Text('暂无收藏生词，后续在单词模块点击收藏即可同步'))
                          : ListView.separated(
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, i) => ListTile(
                                title: Text(
                                  items[i].wordKey,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  '状态：${items[i].status} · 熟悉度 ${items[i].familiarity}/5'
                                  '${items[i].personalNote.isNotEmpty ? ' · ${items[i].personalNote}' : ''}',
                                ),
                              ),
                            ),
                    );
                  },
                ),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.translate_rounded),
              title: const Text('收藏的句子与翻译'),
              subtitle: Text('已收藏 ${stats.favoriteSentenceCount} 句'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showRecordsSheet(
                title: '收藏的句子与翻译',
                body: Consumer(
                  builder: (ctx, ref, _) {
                    final listAsync = ref.watch(favoriteSentencesProvider);
                    return listAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(child: Text('$e')),
                      data: (items) => items.isEmpty
                          ? const Center(child: Text('暂无收藏句子'))
                          : ListView.separated(
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, i) => ListTile(
                                title: Text(items[i].sourceText),
                                subtitle: Text(items[i].targetText),
                              ),
                            ),
                    );
                  },
                ),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.bookmark_added_rounded),
              title: const Text('收藏的文章 / 演讲与断点进度'),
              subtitle: Text('已收藏 ${stats.bookmarkedContentCount} 项'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showRecordsSheet(
                title: '收藏的内容与进度',
                body: Consumer(
                  builder: (ctx, ref, _) {
                    final listAsync = ref.watch(bookmarkedStatesProvider);
                    return listAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(child: Text('$e')),
                      data: (items) => items.isEmpty
                          ? const Center(child: Text('暂无收藏的文章或演讲'))
                          : ListView.separated(
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, i) => ListTile(
                                title: Text(
                                  '[${items[i].moduleType}] ${items[i].targetId}',
                                ),
                                subtitle: Text(
                                  '进度：${(items[i].scrollProgress * 100).toStringAsFixed(0)}% · 倍速 ${items[i].lastPlaybackRate.toStringAsFixed(2)}x',
                                ),
                              ),
                            ),
                    );
                  },
                ),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history_rounded),
              title: const Text('最近学习记录'),
              subtitle: Text('共 ${stats.totalLogCount} 条学习记录'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showRecordsSheet(
                title: '最近学习记录',
                body: Consumer(
                  builder: (ctx, ref, _) {
                    final listAsync = ref.watch(recentLearningLogsProvider);
                    return listAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(child: Text('$e')),
                      data: (items) => items.isEmpty
                          ? const Center(child: Text('暂无学习记录，开始学习后将自动累计打卡与时长'))
                          : ListView.separated(
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, i) => ListTile(
                                title: Text(
                                  '${items[i].moduleType} · ${items[i].action} (${items[i].targetId})',
                                ),
                                subtitle: Text(
                                  '${_formatTimestamp(items[i].createdAt)} · 时长 ${_formatDuration(items[i].durationSec)} · ${items[i].playbackRate.toStringAsFixed(2)}x',
                                ),
                              ),
                            ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildPreferencesCard(BuildContext context, UserProfile profile) {
    final theme = Theme.of(context);
    final selectedTheme = _parseThemeMode(profile.themeMode);
    final validVoice =
        EdgeTtsClient.recommendedVoices.containsKey(profile.defaultTtsVoice)
        ? profile.defaultTtsVoice
        : EdgeTtsClient.recommendedVoices.keys.first;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AzTheme.floatingCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Row(
              children: [
                Icon(Icons.tune_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '学习偏好设置',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Chip(
                  visualDensity: VisualDensity.compact,
                  label: const Text('可随备份互通', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text('外观主题', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('跟随系统'),
                  icon: Icon(Icons.brightness_auto_rounded),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('浅色'),
                  icon: Icon(Icons.light_mode_rounded),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('深色'),
                  icon: Icon(Icons.dark_mode_rounded),
                ),
              ],
              selected: {selectedTheme},
              onSelectionChanged: (set) async {
                final next = set.first;
                await ref.read(themeModeProvider.notifier).setThemeMode(next);
                await ref
                    .read(userDbProvider)
                    .updateProfile(themeMode: next.name);
              },
            ),
            const SizedBox(height: 16),
            const Text(
              '默认 Edge Neural TTS 音色（免配置）',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: validVoice,
              items: EdgeTtsClient.recommendedVoices.entries
                  .map(
                    (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                  )
                  .toList(),
              onChanged: (v) async {
                if (v == null) return;
                await ref.read(userDbProvider).updateProfile(defaultTtsVoice: v);
              },
            ),
            const SizedBox(height: 16),
            Text(
              '默认播放倍速：${profile.defaultPlaybackRate.toStringAsFixed(2)}x（范围 0.50x–2.00x）',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Slider(
              value: profile.defaultPlaybackRate.clamp(0.5, 2.0),
              min: 0.5,
              max: 2.0,
              divisions: 30,
              label: '${profile.defaultPlaybackRate.toStringAsFixed(2)}x',
              onChanged: (v) async {
                final rounded = double.parse(v.toStringAsFixed(2));
                await ref
                    .read(userDbProvider)
                    .updateProfile(defaultPlaybackRate: rounded);
                await ref
                    .read(azAudioProvider.notifier)
                    .setPlaybackRate(rounded);
              },
            ),
            Text(
              '缓慢听力默认倍速：${profile.slowModeRate.toStringAsFixed(2)}x（范围 0.50x–0.85x）',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Slider(
              value: profile.slowModeRate.clamp(0.50, 0.85),
              min: 0.50,
              max: 0.85,
              divisions: 7,
              label: '${profile.slowModeRate.toStringAsFixed(2)}x',
              onChanged: (v) async {
                final rounded = double.parse(v.toStringAsFixed(2));
                await ref
                    .read(userDbProvider)
                    .updateProfile(slowModeRate: rounded);
                await ref
                    .read(azAudioProvider.notifier)
                    .setSlowModeRate(rounded);
              },
            ),
          ],
        ),
    );
  }

  Widget _buildLocalDeepSeekCard(
    BuildContext context,
    AsyncValue<EnvConfig> envAsync,
  ) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: envAsync.when(
          loading: () => const CircularProgressIndicator(),
          error: (e, _) => Text('读取配置失败：$e'),
          data: (env) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.lock_rounded, color: Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'DeepSeek API 本机配置',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Chip(
                    visualDensity: VisualDensity.compact,
                    backgroundColor: Colors.orange.withValues(alpha: 0.14),
                    label: const Text(
                      '仅存本机 · 绝不导出/同步',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.deepOrange,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '当前状态：${env.hasDeepSeekApiKey ? '已配置 (${env.maskedApiKey})' : '未配置'}'
                ' · 模型：${env.deepSeekModel}\n'
                '${Platform.isWindows ? '保存路径：${env.userEnvPath ?? r'%APPDATA%\AZ\.env'}（用户可写目录，无需修改安装目录）' : '保存方式：本机应用私有存储'}\n'
                '${env.loadedEnvPath != null ? '当前已加载：${env.loadedEnvPath}\n' : ''}'
                '无论导出 .azbackup.json 备份还是未来云同步，均绝对不包含此 Key。',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _apiKeyController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: Platform.isWindows
                      ? 'DEEPSEEK_API_KEY（写入 %APPDATA%\\AZ\\.env）'
                      : '本机 DEEPSEEK_API_KEY（仅存本机）',
                  hintText: 'sk-... 或平台接入 Key',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _baseUrlController,
                      decoration: InputDecoration(
                        labelText: 'Base URL（可选）',
                        hintText: env.deepSeekBaseUrl,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _modelController,
                      decoration: InputDecoration(
                        labelText: 'Model（可选）',
                        hintText: env.deepSeekModel,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: () async {
                      await ref
                          .read(envConfigProvider.notifier)
                          .saveOverride(
                            apiKey: _apiKeyController.text,
                            baseUrl: _baseUrlController.text,
                            model: _modelController.text,
                          );
                      _apiKeyController.clear();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              Platform.isWindows
                                  ? '已保存到 ${env.userEnvPath ?? r'%APPDATA%\AZ\.env'}（绝不会进入备份文件或代码仓库）'
                                  : '已保存到本机配置（绝不会进入备份文件或代码仓库）',
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text('保存到本机'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        ref.read(envConfigProvider.notifier).reload(),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('重新读取 .env'),
                  ),
                  if (env.usingLocalOverride)
                    TextButton(
                      onPressed: () =>
                          ref.read(envConfigProvider.notifier).clearOverride(),
                      child: Text(Platform.isWindows ? '清除本机 Key' : '清除本机覆盖'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDataManagementCard(
    BuildContext context,
    LocalSyncMetaInfo? syncMeta,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AzTheme.floatingCardDecoration(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Row(
              children: [
                Icon(Icons.sync_alt_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '数据管理与 PC / Android 互通',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '第一步：通过 .azbackup.json 备份文件在 Windows 与 Android 之间自由导入合并（按 UTC 时间戳新者胜出，保留软删除，绝不含 API Key）。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: _isBusySync ? null : _exportBackup,
                  icon: const Icon(Icons.upload_file_rounded),
                  label: const Text('导出学习备份 (.azbackup.json)'),
                ),
                OutlinedButton.icon(
                  onPressed: _isBusySync ? null : _importBackup,
                  icon: const Icon(Icons.download_for_offline_outlined),
                  label: const Text('导入备份并智能合并'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '最近导出：${_formatTimestamp(syncMeta?.lastExportAtMs)} · '
              '最近导入：${_formatTimestamp(syncMeta?.lastImportAtMs)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.45,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.cloud_outlined, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '第二步云端自动同步（WebDAV 首选 / GitHub 私有仓库备选）接口已预留，后续 Phase 开启后将直接复用当前数据表与合并引擎。',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 28),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.storage_rounded),
              title: const Text('Edge Neural TTS 本地音频缓存'),
              subtitle: Text('当前本机占用：${_formatBytes(_cacheBytes)}（不参与导出同步）'),
              trailing: OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(azTtsServiceProvider).clearCache();
                  await _refreshCacheSize();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已清理本地 TTS 音频缓存')),
                    );
                  }
                },
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('清理缓存'),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.restart_alt_rounded,
                color: theme.colorScheme.error,
              ),
              title: const Text('清空学习记录与收藏'),
              subtitle: const Text('采用软删除标记，方便多端同步一致；不影响预置词库与 .env 配置'),
              trailing: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('确认清空全部学习记录？'),
                      content: const Text(
                        '将软删除本机全部生词进度、句子收藏、学习打卡与阅读进度（建议先导出备份）。此操作不会删除预置教材与 DeepSeek Key。',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('取消'),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: theme.colorScheme.error,
                          ),
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text('确认清空'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await ref.read(userDbProvider).softResetAllLearningData();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('已清空本机学习记录')),
                      );
                    }
                  }
                },
                child: const Text('清空数据'),
              ),
            ),
          ],
        ),
    );
  }
}
