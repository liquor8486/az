import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/update/app_update_service.dart';
import '../../core/widgets/global_mini_player.dart';
import '../theme/az_theme.dart';

class AzNavItem {
  const AzNavItem({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.group,
  });

  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String group;
}

const List<AzNavItem> azNavItems = [
  AzNavItem(
    path: '/home',
    label: '首页',
    icon: Icons.space_dashboard_outlined,
    selectedIcon: Icons.space_dashboard_rounded,
    group: '概览',
  ),
  AzNavItem(
    path: '/phonetics',
    label: '字母音标',
    icon: Icons.record_voice_over_outlined,
    selectedIcon: Icons.record_voice_over_rounded,
    group: '基础与核心',
  ),
  AzNavItem(
    path: '/pos',
    label: '词性详解',
    icon: Icons.category_outlined,
    selectedIcon: Icons.category_rounded,
    group: '基础与核心',
  ),
  AzNavItem(
    path: '/grammar',
    label: '系统语法',
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book_rounded,
    group: '基础与核心',
  ),
  AzNavItem(
    path: '/vocabulary',
    label: '趣味单词',
    icon: Icons.style_outlined,
    selectedIcon: Icons.style_rounded,
    group: '基础与核心',
  ),
  AzNavItem(
    path: '/translator',
    label: '翻译对话',
    icon: Icons.translate_outlined,
    selectedIcon: Icons.translate_rounded,
    group: '基础与核心',
  ),
  AzNavItem(
    path: '/speeches',
    label: '著名演讲',
    icon: Icons.campaign_outlined,
    selectedIcon: Icons.campaign_rounded,
    group: '精听与阅读',
  ),
  AzNavItem(
    path: '/listening',
    label: '听力中心',
    icon: Icons.headphones_outlined,
    selectedIcon: Icons.headphones_rounded,
    group: '精听与阅读',
  ),
  AzNavItem(
    path: '/blog',
    label: '学习博客',
    icon: Icons.article_outlined,
    selectedIcon: Icons.article_rounded,
    group: '精听与阅读',
  ),
  AzNavItem(
    path: '/profile',
    label: '个人中心',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
    group: '我的',
  ),
];

/// 自适应主壳：
/// - Windows 桌面/宽屏 (>= 880px): 分组精装侧栏 + 内容区 + 底部全局播控坞
/// - Android 移动端 (< 880px): 底部核心 5 Tab + 抽屉全模块导航 + 底部全局播控坞
class AzAdaptiveShell extends ConsumerWidget {
  const AzAdaptiveShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  int get _selectedIndex {
    final idx = azNavItems.indexWhere((item) => location.startsWith(item.path));
    return idx >= 0 ? idx : 0;
  }

  static const _mobileTabIndices = [0, 1, 4, 7, 9];

  Widget _buildNavIcon(
    AzNavItem item, {
    required bool selected,
    required bool hasUpdate,
    Color? color,
    double size = 20,
  }) {
    final icon = Icon(
      selected ? item.selectedIcon : item.icon,
      color: color,
      size: size,
    );
    if (item.path == '/profile' && hasUpdate) {
      return Badge(child: icon);
    }
    return icon;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUpdate = ref.watch(appUpdateProvider).hasUpdate;
    final themeMode = ref.watch(themeModeProvider);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 880;
    final isExtended = width >= 1120;
    final currentItem = azNavItems[_selectedIndex];
    final theme = Theme.of(context);
    final isDark = AzTheme.isDark(context);

    if (isWide) {
      return Scaffold(
        body: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  _StudioSidebar(
                    extended: isExtended,
                    selectedIndex: _selectedIndex,
                    hasUpdate: hasUpdate,
                    isDark: isDark,
                    themeMode: themeMode,
                    onSelect: (path) => context.go(path),
                    onToggleTheme: () {
                      final next = isDark ? ThemeMode.light : ThemeMode.dark;
                      ref.read(themeModeProvider.notifier).setThemeMode(next);
                    },
                  ),
                  Expanded(child: child),
                ],
              ),
            ),
            const GlobalMiniPlayer(),
          ],
        ),
      );
    }

    // Mobile layout
    final mobileSelected = _mobileTabIndices.indexOf(_selectedIndex);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            _BrandGlyph(size: 28),
            const SizedBox(width: 10),
            Text(
              currentItem.label,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      drawer: Drawer(
        backgroundColor: AzTheme.sidebarColor(context),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 14),
                child: Row(
                  children: [
                    const _BrandGlyph(size: 36),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AZ 英语学习',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'v$kAzAppVersion · 跨平台学习工作台',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(),
              const SizedBox(height: 8),
              for (var i = 0; i < azNavItems.length; i++)
                _SidebarNavButton(
                  item: azNavItems[i],
                  extended: true,
                  selected: i == _selectedIndex,
                  hasUpdate: hasUpdate,
                  onTap: () {
                    Navigator.of(context).pop();
                    context.go(azNavItems[i].path);
                  },
                ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(child: child),
          const GlobalMiniPlayer(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AzTheme.sidebarColor(context),
        selectedIndex: mobileSelected >= 0 ? mobileSelected : 0,
        onDestinationSelected: (tabIdx) =>
            context.go(azNavItems[_mobileTabIndices[tabIdx]].path),
        destinations: _mobileTabIndices.map((idx) {
          final item = azNavItems[idx];
          return NavigationDestination(
            icon: _buildNavIcon(item, selected: false, hasUpdate: hasUpdate),
            selectedIcon: _buildNavIcon(
              item,
              selected: true,
              hasUpdate: hasUpdate,
            ),
            label: item.label,
          );
        }).toList(),
      ),
    );
  }
}

class _BrandGlyph extends StatelessWidget {
  const _BrandGlyph({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D9488), Color(0xFF14B8A6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D9488).withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'A',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.56,
          height: 1.0,
        ),
      ),
    );
  }
}

class _StudioSidebar extends StatelessWidget {
  const _StudioSidebar({
    required this.extended,
    required this.selectedIndex,
    required this.hasUpdate,
    required this.isDark,
    required this.themeMode,
    required this.onSelect,
    required this.onToggleTheme,
  });

  final bool extended;
  final int selectedIndex;
  final bool hasUpdate;
  final bool isDark;
  final ThemeMode themeMode;
  final ValueChanged<String> onSelect;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor = AzTheme.subtleBorderColor(context);

    // 主学习导航（不含个人中心；个人中心固定锚定在侧栏底部，720p 下零裁切、更新角标常显）
    final mainItems = [
      for (var i = 0; i < azNavItems.length; i++)
        if (azNavItems[i].path != '/profile') (i, azNavItems[i]),
    ];
    final profileIndex = azNavItems.indexWhere((e) => e.path == '/profile');
    final groups = <String>[];
    for (final (_, item) in mainItems) {
      if (!groups.contains(item.group)) groups.add(item.group);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: extended ? 228 : 74,
      decoration: BoxDecoration(
        color: AzTheme.sidebarColor(context),
        border: Border(right: BorderSide(color: borderColor, width: 1)),
      ),
      child: Column(
        children: [
          // 品牌头
          Padding(
            padding: EdgeInsets.fromLTRB(
              extended ? 16 : 0,
              16,
              extended ? 14 : 0,
              10,
            ),
            child: Row(
              mainAxisAlignment: extended
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                const _BrandGlyph(size: 34),
                if (extended) ...[
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'AZ English',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: AzTheme.brandTeal.withValues(
                                  alpha: isDark ? 0.22 : 0.12,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'v$kAzAppVersion',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '从 A 到 Z 系统学英语',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // 分组主导航区
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: extended ? 12 : 10,
                vertical: 2,
              ),
              children: [
                for (final group in groups) ...[
                  if (extended)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 9, 10, 4),
                      child: Text(
                        group,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.72,
                          ),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          fontSize: 10.5,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 6),
                  for (final (idx, item) in mainItems)
                    if (item.group == group)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: _SidebarNavButton(
                          item: item,
                          extended: extended,
                          selected: idx == selectedIndex,
                          hasUpdate: hasUpdate,
                          onTap: () => onSelect(item.path),
                        ),
                      ),
                ],
              ],
            ),
          ),

          // 底部固定锚定区：个人中心（常显更新角标）+ 深浅主题一键切换
          Container(
            padding: EdgeInsets.fromLTRB(
              extended ? 12 : 10,
              8,
              extended ? 12 : 10,
              10,
            ),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: borderColor, width: 1)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (profileIndex >= 0) ...[
                  _SidebarNavButton(
                    item: azNavItems[profileIndex],
                    extended: extended,
                    selected: profileIndex == selectedIndex,
                    hasUpdate: hasUpdate,
                    onTap: () => onSelect(azNavItems[profileIndex].path),
                  ),
                  const SizedBox(height: 4),
                ],
                Tooltip(
                  message: isDark ? '切换到浅色主题' : '切换到深色主题',
                  child: InkWell(
                    onTap: onToggleTheme,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: extended ? 10 : 0,
                        vertical: 7,
                      ),
                      child: Row(
                        mainAxisAlignment: extended
                            ? MainAxisAlignment.start
                            : MainAxisAlignment.center,
                        children: [
                          Icon(
                            isDark
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                            size: 17,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          if (extended) ...[
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                isDark ? '浅色外观' : '深色外观',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.swap_horiz_rounded,
                              size: 15,
                              color: theme.colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.65),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavButton extends StatefulWidget {
  const _SidebarNavButton({
    required this.item,
    required this.extended,
    required this.selected,
    required this.hasUpdate,
    required this.onTap,
  });

  final AzNavItem item;
  final bool extended;
  final bool selected;
  final bool hasUpdate;
  final VoidCallback onTap;

  @override
  State<_SidebarNavButton> createState() => _SidebarNavButtonState();
}

class _SidebarNavButtonState extends State<_SidebarNavButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = AzTheme.isDark(context);

    final bgColor = widget.selected
        ? AzTheme.brandTeal.withValues(alpha: isDark ? 0.18 : 0.11)
        : (_hovered
              ? scheme.onSurface.withValues(alpha: isDark ? 0.05 : 0.04)
              : Colors.transparent);

    final fgColor = widget.selected
        ? scheme.primary
        : (_hovered ? scheme.onSurface : scheme.onSurfaceVariant);

    final iconWidget = Icon(
      widget.selected ? widget.item.selectedIcon : widget.item.icon,
      size: 19,
      color: fgColor,
    );

    final content = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          height: 35,
          padding: EdgeInsets.symmetric(horizontal: widget.extended ? 10 : 0),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(11),
            border: widget.selected
                ? Border.all(
                    color: AzTheme.brandTeal.withValues(
                      alpha: isDark ? 0.35 : 0.25,
                    ),
                    width: 1,
                  )
                : null,
          ),
          child: Row(
            mainAxisAlignment: widget.extended
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              if (widget.extended)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 3,
                  height: widget.selected ? 16 : 0,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              widget.item.path == '/profile' && widget.hasUpdate
                  ? Badge(child: iconWidget)
                  : iconWidget,
              if (widget.extended) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 13.5,
                      fontWeight: widget.selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: fgColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (widget.extended) return content;
    return Tooltip(message: widget.item.label, child: content);
  }
}
