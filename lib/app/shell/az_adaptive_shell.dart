import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/env_config.dart';
import '../../core/update/app_update_service.dart';
import '../../core/widgets/global_mini_player.dart';
import '../../data/db/database_providers.dart';
import '../theme/az_theme.dart';

class AzSubRoute {
  const AzSubRoute({required this.path, required this.label});

  final String path;
  final String label;
}

class AzTopSection {
  const AzTopSection({
    required this.id,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.defaultPath,
    required this.routes,
  });

  final String id;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String defaultPath;
  final List<AzSubRoute> routes;

  bool matches(String location) =>
      routes.any((r) => location.startsWith(r.path));
}

const List<AzTopSection> azTopSections = [
  AzTopSection(
    id: 'explore',
    label: '探索',
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore_rounded,
    defaultPath: '/home',
    routes: [AzSubRoute(path: '/home', label: '首页')],
  ),
  AzTopSection(
    id: 'foundation',
    label: '基础',
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book_rounded,
    defaultPath: '/phonetics',
    routes: [
      AzSubRoute(path: '/phonetics', label: '字母与音标'),
      AzSubRoute(path: '/pos', label: '词性详解'),
      AzSubRoute(path: '/grammar', label: '系统语法'),
    ],
  ),
  AzTopSection(
    id: 'vocab',
    label: '词汇',
    icon: Icons.style_outlined,
    selectedIcon: Icons.style_rounded,
    defaultPath: '/vocabulary',
    routes: [
      AzSubRoute(path: '/vocabulary', label: '趣味单词'),
      AzSubRoute(path: '/translator', label: '翻译与对话'),
    ],
  ),
  AzTopSection(
    id: 'listening',
    label: '精听',
    icon: Icons.headphones_outlined,
    selectedIcon: Icons.headphones_rounded,
    defaultPath: '/speeches',
    routes: [
      AzSubRoute(path: '/speeches', label: '著名演讲'),
      AzSubRoute(path: '/listening', label: '听力中心'),
      AzSubRoute(path: '/blog', label: '学习博客'),
    ],
  ),
  AzTopSection(
    id: 'profile',
    label: '我的',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
    defaultPath: '/profile',
    routes: [AzSubRoute(path: '/profile', label: '个人中心')],
  ),
];

/// 现代通透顶部导航主壳（彻底告别后台管理系统侧边栏）：
/// - 桌面宽屏 (>= 760px)：顶部悬浮分段胶囊导航栏 + 全宽通透画布 + 底部轻盈悬浮播控坞
/// - 移动窄屏 (< 760px)：顶部极简标题 + 组内子胶囊 + 底部 5 Tab 导航 + 播控坞
class AzAdaptiveShell extends ConsumerWidget {
  const AzAdaptiveShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  int get _activeSectionIndex {
    final idx = azTopSections.indexWhere((s) => s.matches(location));
    return idx >= 0 ? idx : 0;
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
    final hasUpdate = ref.watch(appUpdateProvider).hasUpdate;
    final envAsync = ref.watch(envConfigProvider);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 760;
    final isDark = AzTheme.isDark(context);
    final activeIdx = _activeSectionIndex;
    final activeSection = azTopSections[activeIdx];
    final hasSubRoutes = activeSection.routes.length > 1;

    return Scaffold(
      backgroundColor: AzTheme.canvasColor(context),
      body: Container(
        decoration: AzTheme.atmosphericBackground(context),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // 1. 顶部通透悬浮导航栏
              if (isWide)
                _DesktopTopGlassBar(
                  activeIndex: activeIdx,
                  hasUpdate: hasUpdate,
                  isDark: isDark,
                  hasDeepSeekKey:
                      envAsync.asData?.value.hasDeepSeekApiKey ?? false,
                  onSelectSection: (s) => context.go(s.defaultPath),
                  onToggleTheme: () => _toggleTheme(ref, isDark),
                  onOpenProfile: () => context.go('/profile'),
                )
              else
                _MobileTopBar(
                  title: activeSection.label,
                  isDark: isDark,
                  onToggleTheme: () => _toggleTheme(ref, isDark),
                ),

              // 2. 分组二级子导航胶囊（仅当当前模块含子页时显示）
              if (hasSubRoutes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _SubRoutePillBar(
                    routes: activeSection.routes,
                    location: location,
                    onSelect: (path) => context.go(path),
                  ),
                ),

              // 3. 主内容视口（独立滚动，绝不被底部播控条遮挡裁切）
              Expanded(child: child),

              // 4. 轻盈居中的底部悬浮音频播控坞
              const GlobalMiniPlayer(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              backgroundColor: AzTheme.cardSurfaceColor(context),
              surfaceTintColor: Colors.transparent,
              selectedIndex: activeIdx,
              onDestinationSelected: (idx) =>
                  context.go(azTopSections[idx].defaultPath),
              destinations: azTopSections.map((s) {
                final icon = Icon(s.icon, size: 20);
                final selectedIcon = Icon(s.selectedIcon, size: 20);
                final showDot = s.id == 'profile' && hasUpdate;
                return NavigationDestination(
                  icon: showDot ? Badge(child: icon) : icon,
                  selectedIcon: showDot ? Badge(child: selectedIcon) : selectedIcon,
                  label: s.label,
                );
              }).toList(),
            ),
    );
  }
}

class _DesktopTopGlassBar extends StatelessWidget {
  const _DesktopTopGlassBar({
    required this.activeIndex,
    required this.hasUpdate,
    required this.isDark,
    required this.hasDeepSeekKey,
    required this.onSelectSection,
    required this.onToggleTheme,
    required this.onOpenProfile,
  });

  final int activeIndex;
  final bool hasUpdate;
  final bool isDark;
  final bool hasDeepSeekKey;
  final ValueChanged<AzTopSection> onSelectSection;
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 12, 28, 8),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Row(
            children: [
              // 左侧：极简品牌标识
              InkWell(
                onTap: () => onSelectSection(azTopSections.first),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0D9488), Color(0xFF14B8A6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(9),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0D9488)
                                  .withValues(alpha: 0.24),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'A',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                            height: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'AZ',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'English',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // 中央：Apple 风格悬浮分段胶囊导航
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.black.withValues(alpha: 0.045),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < azTopSections.length; i++)
                      _SegmentedNavPill(
                        section: azTopSections[i],
                        selected: i == activeIndex,
                        showBadge:
                            azTopSections[i].id == 'profile' && hasUpdate,
                        onTap: () => onSelectSection(azTopSections[i]),
                      ),
                  ],
                ),
              ),

              const Spacer(),

              // 右侧：AI 状态微指示 + 主题切换
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Tooltip(
                    message: hasDeepSeekKey
                        ? 'DeepSeek API 已就绪'
                        : '前往个人中心配置 DeepSeek Key',
                    child: InkWell(
                      onTap: onOpenProfile,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: AzTheme.floatingCardDecoration(
                          context,
                          radius: 999,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6.5,
                              height: 6.5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: hasDeepSeekKey
                                    ? AzTheme.brandAccent(context)
                                    : AzTheme.warmAmber,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              hasDeepSeekKey ? 'AI 就绪' : '配置 AI',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: isDark ? '切换为浅色模式' : '切换为深色模式',
                    child: InkWell(
                      onTap: onToggleTheme,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: AzTheme.floatingCardDecoration(
                          context,
                          radius: 999,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          isDark
                              ? Icons.wb_sunny_outlined
                              : Icons.dark_mode_outlined,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentedNavPill extends StatefulWidget {
  const _SegmentedNavPill({
    required this.section,
    required this.selected,
    required this.showBadge,
    required this.onTap,
  });

  final AzTopSection section;
  final bool selected;
  final bool showBadge;
  final VoidCallback onTap;

  @override
  State<_SegmentedNavPill> createState() => _SegmentedNavPillState();
}

class _SegmentedNavPillState extends State<_SegmentedNavPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = AzTheme.isDark(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            color: widget.selected
                ? AzTheme.cardSurfaceColor(context)
                : (_hovered
                      ? scheme.onSurface.withValues(alpha: isDark ? 0.06 : 0.04)
                      : Colors.transparent),
            borderRadius: BorderRadius.circular(999),
            boxShadow: widget.selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.30 : 0.07,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.section.label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 13.5,
                  fontWeight: widget.selected
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: widget.selected
                      ? scheme.onSurface
                      : scheme.onSurfaceVariant,
                ),
              ),
              if (widget.showBadge) ...[
                const SizedBox(width: 5),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AzTheme.brandAccent(context),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SubRoutePillBar extends StatelessWidget {
  const _SubRoutePillBar({
    required this.routes,
    required this.location,
    required this.onSelect,
  });

  final List<AzSubRoute> routes;
  final String location;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: routes.map((r) {
        final active = location.startsWith(r.path);
        return InkWell(
          onTap: () => onSelect(r.path),
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: active
                  ? scheme.onSurface
                  : AzTheme.elevatedSurfaceColor(context),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              r.label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: active ? scheme.surface : scheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _MobileTopBar extends StatelessWidget {
  const _MobileTopBar({
    required this.title,
    required this.isDark,
    required this.onToggleTheme,
  });

  final String title;
  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 14, 6),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AzTheme.brandTeal,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: const Text(
              'A',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: onToggleTheme,
            icon: Icon(
              isDark ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
