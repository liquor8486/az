import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/az_audio_controller.dart';
import '../../core/config/env_config.dart';
import '../../core/design/az_kit.dart';
import '../../core/update/app_update_service.dart';
import '../../core/widgets/global_mini_player.dart';
import '../../data/db/content_db.dart';
import '../../data/db/database_providers.dart';
import '../../features/profile/providers/profile_providers.dart';
import '../theme/az_theme.dart';

class AzNavEntry {
  const AzNavEntry({
    required this.path,
    required this.label,
    required this.subtitle,
    required this.group,
    required this.icon,
    this.badgeBuilder,
  });

  final String path;
  final String label;
  final String subtitle;
  final String group;
  final IconData icon;
  final String Function(ContentStats stats)? badgeBuilder;
}

final List<AzNavEntry> azStudioRoutes = [
  const AzNavEntry(
    path: '/home',
    label: '今日工作台',
    subtitle: '每日精研词卡、声学语音试听室与经典演讲双语速览',
    group: '工作台',
    icon: Icons.space_dashboard_outlined,
  ),
  AzNavEntry(
    path: '/phonetics',
    label: '字母与音标',
    subtitle: '26 英文字母 + 48 国际音标口型舌位与真人发音跟读',
    group: '语言基石',
    icon: Icons.graphic_eq_rounded,
    badgeBuilder: (s) => '${s.totalPhonetics}',
  ),
  AzNavEntry(
    path: '/pos',
    label: '八大词性',
    subtitle: '核心词类语法职能、高频句法规则与双语例句试听',
    group: '语言基石',
    icon: Icons.account_tree_outlined,
    badgeBuilder: (s) => '${s.posCount}',
  ),
  AzNavEntry(
    path: '/grammar',
    label: '系统语法',
    subtitle: '结构化章节目录、对比速查表与例句拆解打卡',
    group: '语言基石',
    icon: Icons.menu_book_outlined,
    badgeBuilder: (s) => '${s.grammarCount}',
  ),
  const AzNavEntry(
    path: '/translator',
    label: '精译与陪练',
    subtitle: 'DeepSeek 双语互译、句型语法剖析与 AI 口语对话导师',
    group: '翻译与 AI',
    icon: Icons.translate_rounded,
  ),
  AzNavEntry(
    path: '/speeches',
    label: '著名演讲厅',
    subtitle: '传世名篇逐句时间轴对照、点句精听、盲听回译与金句收藏',
    group: '精听与阅读',
    icon: Icons.record_voice_over_outlined,
    badgeBuilder: (s) => '${s.speechCount}',
  ),
  const AzNavEntry(
    path: '/listening',
    label: '缓慢听力室',
    subtitle: '0.5x–2.0x 变速不变调三步精听训练法与弱读连读捕捉',
    group: '精听与阅读',
    icon: Icons.hearing_rounded,
  ),
  AzNavEntry(
    path: '/blog',
    label: '精读专栏',
    subtitle: '英语学习方法论与深度文章阅读、进度保存与语音导读',
    group: '精听与阅读',
    icon: Icons.article_outlined,
    badgeBuilder: (s) => '${s.blogCount}',
  ),
  const AzNavEntry(
    path: '/profile',
    label: '个人中心',
    subtitle: '个人资料、连续打卡与学习时长统计、生词与金句收藏资产',
    group: '账户与系统',
    icon: Icons.person_outline_rounded,
  ),
  const AzNavEntry(
    path: '/settings',
    label: '设置',
    subtitle: '外观主题、音频音色与倍速、每日学习目标、本机 AI 密钥、数据同步与软件更新',
    group: '账户与系统',
    icon: Icons.tune_rounded,
  ),
];

/// Linear / Craft / Suira 级内嵌画布桌面框架：
/// - 桌面端 (>= 860px)：与原生标题栏零接缝融合的外框侧栏 + 圆角微边线内嵌工作台 + 驻留声学播控台
/// - 移动端 (< 860px)：顶部紧凑导航 + 全功能抽屉 + 底部播控与五栏导航
class AzAdaptiveShell extends ConsumerWidget {
  const AzAdaptiveShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  AzNavEntry get _currentEntry {
    return azStudioRoutes.firstWhere(
      (e) => location.startsWith(e.path),
      orElse: () => azStudioRoutes.first,
    );
  }

  int get _mobileTabIndex {
    if (location.startsWith('/phonetics') ||
        location.startsWith('/pos') ||
        location.startsWith('/grammar')) {
      return 1;
    }
    if (location.startsWith('/translator')) {
      return 2;
    }
    if (location.startsWith('/speeches') ||
        location.startsWith('/listening') ||
        location.startsWith('/blog')) {
      return 3;
    }
    if (location.startsWith('/profile') || location.startsWith('/settings')) {
      return 4;
    }
    return 0;
  }

  Future<void> _toggleTheme(WidgetRef ref, bool isCurrentlyDark) async {
    final next = isCurrentlyDark ? ThemeMode.light : ThemeMode.dark;
    await ref.read(themeModeProvider.notifier).setThemeMode(next);
    try {
      await ref.read(userDbProvider).updateProfile(themeMode: next.name);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 860;
    final isDark = AzTheme.isDark(context);
    final hasUpdate = ref.watch(appUpdateProvider).hasUpdate;
    final hasAiKey =
        ref.watch(envConfigProvider).asData?.value.hasDeepSeekApiKey ?? false;
    final stats = ref.watch(contentStatsProvider).asData?.value;
    final current = _currentEntry;

    if (isDesktop) {
      return Scaffold(
        backgroundColor: AzTheme.frameColor(context),
        body: Row(
          children: [
            _DesktopStudioSidebar(
              location: location,
              isDark: isDark,
              hasUpdate: hasUpdate,
              hasAiKey: hasAiKey,
              contentStats: stats,
              onNavigate: (path) => context.go(path),
              onToggleTheme: () => _toggleTheme(ref, isDark),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.fromLTRB(0, 6, 10, 10),
                decoration: AzTheme.stageDecoration(context),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _StageTopHeader(
                      entry: current,
                      hasAiKey: hasAiKey,
                      onOpenTranslator: () => context.go('/translator'),
                    ),
                    Expanded(child: child),
                    const GlobalMiniPlayer(dockedInStage: true),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AzTheme.canvasColor(context),
      drawer: Drawer(
        backgroundColor: AzTheme.frameColor(context),
        surfaceTintColor: Colors.transparent,
        width: 256,
        child: SafeArea(
          child: _DesktopStudioSidebar(
            location: location,
            isDark: isDark,
            hasUpdate: hasUpdate,
            hasAiKey: hasAiKey,
            contentStats: stats,
            onNavigate: (path) {
              Navigator.of(context).pop();
              context.go(path);
            },
            onToggleTheme: () => _toggleTheme(ref, isDark),
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _MobileStageHeader(
              entry: current,
              isDark: isDark,
              hasUpdate: hasUpdate,
              onToggleTheme: () => _toggleTheme(ref, isDark),
              onOpenSettings: () => context.go('/settings'),
            ),
            Expanded(child: child),
            const GlobalMiniPlayer(dockedInStage: false),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        height: 62,
        backgroundColor: AzTheme.cardSurfaceColor(context),
        surfaceTintColor: Colors.transparent,
        selectedIndex: _mobileTabIndex,
        onDestinationSelected: (idx) {
          const targets = [
            '/home',
            '/phonetics',
            '/translator',
            '/speeches',
            '/profile',
          ];
          context.go(targets[idx]);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined, size: 20),
            selectedIcon: Icon(Icons.space_dashboard_rounded, size: 20),
            label: '工作台',
          ),
          const NavigationDestination(
            icon: Icon(Icons.graphic_eq_rounded, size: 20),
            selectedIcon: Icon(Icons.graphic_eq_rounded, size: 20),
            label: '基石',
          ),
          const NavigationDestination(
            icon: Icon(Icons.translate_rounded, size: 20),
            selectedIcon: Icon(Icons.translate_rounded, size: 20),
            label: '精译',
          ),
          const NavigationDestination(
            icon: Icon(Icons.headphones_outlined, size: 20),
            selectedIcon: Icon(Icons.headphones_rounded, size: 20),
            label: '精听',
          ),
          NavigationDestination(
            icon: hasUpdate
                ? const Badge(child: Icon(Icons.person_outline_rounded, size: 20))
                : const Icon(Icons.person_outline_rounded, size: 20),
            selectedIcon: const Icon(Icons.person_rounded, size: 20),
            label: '我的',
          ),
        ],
      ),
    );
  }
}

class _DesktopStudioSidebar extends ConsumerWidget {
  const _DesktopStudioSidebar({
    required this.location,
    required this.isDark,
    required this.hasUpdate,
    required this.hasAiKey,
    required this.contentStats,
    required this.onNavigate,
    required this.onToggleTheme,
  });

  final String location;
  final bool isDark;
  final bool hasUpdate;
  final bool hasAiKey;
  final ContentStats? contentStats;
  final ValueChanged<String> onNavigate;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).asData?.value;
    final userStats = ref.watch(userLearningStatsProvider).asData?.value;
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    final goalMin = profile?.dailyGoalMinutes ?? 20;
    final todayMin = ((userStats?.todayStudySeconds ?? 0) / 60.0);
    final goalRatio = goalMin > 0 ? (todayMin / goalMin).clamp(0.0, 1.0) : 0.0;
    final avatar = resolvePresetAvatar(profile?.avatarValue ?? 'owl');

    final groups = <String, List<AzNavEntry>>{};
    for (final entry in azStudioRoutes.where((e) => e.path != '/profile')) {
      groups.putIfAbsent(entry.group, () => []).add(entry);
    }

    return SizedBox(
      width: 216,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. 品牌与快捷外观切换栏
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => onNavigate('/home'),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(7.5),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.22),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'A',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                height: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Text(
                            'AZ Studio',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  Tooltip(
                    message: isDark ? '切换为浅色模式' : '切换为深色模式',
                    child: InkWell(
                      onTap: onToggleTheme,
                      borderRadius: BorderRadius.circular(7),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AzTheme.cardSurfaceColor(
                            context,
                          ).withValues(alpha: isDark ? 0.7 : 0.85),
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(
                            color: AzTheme.subtleBorderColor(context),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          isDark
                              ? Icons.wb_sunny_outlined
                              : Icons.dark_mode_outlined,
                          size: 14.5,
                          color: AzTheme.secondaryTextColor(context),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // 2. 今日精听专注进度条微卡片
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                color: AzTheme.cardSurfaceColor(
                  context,
                ).withValues(alpha: isDark ? 0.65 : 0.78),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AzTheme.subtleBorderColor(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '今日学习目标',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AzTheme.secondaryTextColor(context),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${todayMin.toStringAsFixed(0)}/$goalMin min',
                        style: AzTheme.monoMetricStyle(
                          context,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      minHeight: 4,
                      value: goalRatio > 0 ? goalRatio : 0.06,
                      backgroundColor: AzTheme.elevatedSurfaceColor(context),
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // 3. 模块分组导航树
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final group in groups.entries) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                        child: Text(
                          group.key,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: AzTheme.mutedTextColor(context),
                          ),
                        ),
                      ),
                      for (final item in group.value)
                        _SidebarNavTile(
                          entry: item,
                          selected: location.startsWith(item.path),
                          showDotBadge: item.path == '/settings' && hasUpdate,
                          badgeText: item.path == '/settings' && hasUpdate
                              ? 'NEW'
                              : (contentStats != null &&
                                        item.badgeBuilder != null
                                    ? item.badgeBuilder!(contentStats!)
                                    : null),
                          onTap: () => onNavigate(item.path),
                        ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // 4. 底部个人资料与快捷设置入口
            _ProfileDockButton(
              nickname: profile?.nickname ?? 'AZ Learner',
              avatar: avatar,
              selectedProfile: location.startsWith('/profile'),
              selectedSettings: location.startsWith('/settings'),
              hasAiKey: hasAiKey,
              hasUpdate: hasUpdate,
              onTapProfile: () => onNavigate('/profile'),
              onTapSettings: () => onNavigate('/settings'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarNavTile extends StatefulWidget {
  const _SidebarNavTile({
    required this.entry,
    required this.selected,
    required this.onTap,
    this.badgeText,
    this.showDotBadge = false,
  });

  final AzNavEntry entry;
  final bool selected;
  final String? badgeText;
  final bool showDotBadge;
  final VoidCallback onTap;

  @override
  State<_SidebarNavTile> createState() => _SidebarNavTileState();
}

class _SidebarNavTileState extends State<_SidebarNavTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = AzTheme.isDark(context);
    final accent = AzTheme.brandAccent(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            height: 33,
            padding: const EdgeInsets.symmetric(horizontal: 9),
            decoration: BoxDecoration(
              color: widget.selected
                  ? AzTheme.cardSurfaceColor(context)
                  : (_hovered
                        ? scheme.onSurface.withValues(
                            alpha: isDark ? 0.06 : 0.045,
                          )
                        : Colors.transparent),
              borderRadius: BorderRadius.circular(8.5),
              border: widget.selected
                  ? Border.all(color: AzTheme.subtleBorderColor(context))
                  : null,
              boxShadow: widget.selected && !isDark
                  ? [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.035),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  widget.entry.icon,
                  size: 15.5,
                  color: widget.selected
                      ? accent
                      : AzTheme.mutedTextColor(context),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    widget.entry.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.8,
                      fontWeight: widget.selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: widget.selected
                          ? scheme.onSurface
                          : AzTheme.secondaryTextColor(context),
                    ),
                  ),
                ),
                if (widget.showDotBadge) ...[
                  Container(
                    width: 6.5,
                    height: 6.5,
                    margin: const EdgeInsets.only(right: 5),
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
                if (widget.badgeText != null)
                  Text(
                    widget.badgeText!,
                    style: AzTheme.monoMetricStyle(
                      context,
                      fontSize: 10.5,
                      fontWeight: widget.showDotBadge
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: (widget.selected || widget.showDotBadge)
                          ? accent
                          : AzTheme.mutedTextColor(context),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileDockButton extends StatefulWidget {
  const _ProfileDockButton({
    required this.nickname,
    required this.avatar,
    required this.selectedProfile,
    required this.selectedSettings,
    required this.hasAiKey,
    required this.hasUpdate,
    required this.onTapProfile,
    required this.onTapSettings,
  });

  final String nickname;
  final PresetAvatarOption avatar;
  final bool selectedProfile;
  final bool selectedSettings;
  final bool hasAiKey;
  final bool hasUpdate;
  final VoidCallback onTapProfile;
  final VoidCallback onTapSettings;

  @override
  State<_ProfileDockButton> createState() => _ProfileDockButtonState();
}

class _ProfileDockButtonState extends State<_ProfileDockButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = AzTheme.isDark(context);
    final accent = AzTheme.brandAccent(context);

    return Row(
      children: [
        Expanded(
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: GestureDetector(
              onTap: widget.onTapProfile,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 130),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                decoration: BoxDecoration(
                  color: widget.selectedProfile || _hovered
                      ? AzTheme.cardSurfaceColor(context)
                      : AzTheme.cardSurfaceColor(
                          context,
                        ).withValues(alpha: isDark ? 0.55 : 0.72),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: widget.selectedProfile
                        ? accent.withValues(alpha: 0.5)
                        : AzTheme.subtleBorderColor(context),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 27,
                      height: 27,
                      decoration: BoxDecoration(
                        color: widget.avatar.color.withValues(
                          alpha: isDark ? 0.22 : 0.14,
                        ),
                        borderRadius: BorderRadius.circular(7.5),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        widget.avatar.icon,
                        size: 14.5,
                        color: widget.avatar.color,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.nickname,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.2,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: widget.hasAiKey
                                      ? accent
                                      : AzTheme.warmAmber,
                                ),
                              ),
                              const SizedBox(width: 4.5),
                              Expanded(
                                child: Text(
                                  '个人中心',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: AzTheme.mutedTextColor(context),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Tooltip(
          message: widget.hasUpdate ? '设置（发现新版本）' : '设置',
          child: InkWell(
            onTap: widget.onTapSettings,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 38,
              height: 43,
              decoration: BoxDecoration(
                color: widget.selectedSettings
                    ? AzTheme.cardSurfaceColor(context)
                    : AzTheme.cardSurfaceColor(
                        context,
                      ).withValues(alpha: isDark ? 0.55 : 0.72),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: widget.selectedSettings
                      ? accent.withValues(alpha: 0.5)
                      : AzTheme.subtleBorderColor(context),
                ),
              ),
              alignment: Alignment.center,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: 16.5,
                    color: widget.selectedSettings
                        ? accent
                        : AzTheme.secondaryTextColor(context),
                  ),
                  if (widget.hasUpdate)
                    Positioned(
                      right: -3,
                      top: -3,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StageTopHeader extends ConsumerWidget {
  const _StageTopHeader({
    required this.entry,
    required this.hasAiKey,
    required this.onOpenTranslator,
  });

  final AzNavEntry entry;
  final bool hasAiKey;
  final VoidCallback onOpenTranslator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(azAudioProvider);
    final audioCtrl = ref.read(azAudioProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AzTheme.cardSurfaceColor(context).withValues(alpha: 0.65),
        border: Border(
          bottom: BorderSide(color: AzTheme.subtleBorderColor(context)),
        ),
      ),
      child: Row(
        children: [
          Text(
            entry.group,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AzTheme.mutedTextColor(context),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            child: Text(
              '/',
              style: TextStyle(
                fontSize: 12,
                color: AzTheme.mutedTextColor(context).withValues(alpha: 0.6),
              ),
            ),
          ),
          Text(
            entry.label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              entry.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: AzTheme.mutedTextColor(context),
              ),
            ),
          ),
          const SizedBox(width: 10),
          AzKeycapButton(
            compact: true,
            variant: audio.isSlowMode
                ? AzButtonVariant.accent
                : AzButtonVariant.secondary,
            icon: Icons.hearing_rounded,
            label: audio.isSlowMode
                ? '慢听 ${audio.slowModeRate.toStringAsFixed(2)}x'
                : '慢听模式',
            tooltip: '一键切换全局缓慢听力模式（变速不变调）',
            onPressed: audioCtrl.toggleSlowMode,
          ),
          if (entry.path != '/translator') ...[
            const SizedBox(width: 8),
            AzKeycapButton(
              compact: true,
              variant: AzButtonVariant.secondary,
              icon: Icons.translate_rounded,
              label: hasAiKey ? 'AI 精译' : '翻译台',
              onPressed: onOpenTranslator,
            ),
          ],
        ],
      ),
    );
  }
}

class _MobileStageHeader extends StatelessWidget {
  const _MobileStageHeader({
    required this.entry,
    required this.isDark,
    required this.hasUpdate,
    required this.onToggleTheme,
    required this.onOpenSettings,
  });

  final AzNavEntry entry;
  final bool isDark;
  final bool hasUpdate;
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AzTheme.cardSurfaceColor(context),
        border: Border(
          bottom: BorderSide(color: AzTheme.subtleBorderColor(context)),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.menu_rounded, size: 20),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
          const SizedBox(width: 4),
          Text(
            entry.label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: '设置',
            onPressed: onOpenSettings,
            icon: hasUpdate
                ? const Badge(child: Icon(Icons.tune_rounded, size: 19))
                : const Icon(Icons.tune_rounded, size: 19),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onToggleTheme,
            icon: Icon(
              isDark ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
              size: 19,
            ),
          ),
        ],
      ),
    );
  }
}
