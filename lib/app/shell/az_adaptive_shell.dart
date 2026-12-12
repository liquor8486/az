import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/update/app_update_service.dart';
import '../../core/widgets/global_mini_player.dart';
import '../../data/db/database_providers.dart';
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
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
    group: '开始',
  ),
  AzNavItem(
    path: '/phonetics',
    label: '字母音标',
    icon: Icons.record_voice_over_outlined,
    selectedIcon: Icons.record_voice_over_rounded,
    group: '基础与词汇',
  ),
  AzNavItem(
    path: '/pos',
    label: '词性详解',
    icon: Icons.category_outlined,
    selectedIcon: Icons.category_rounded,
    group: '基础与词汇',
  ),
  AzNavItem(
    path: '/grammar',
    label: '系统语法',
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book_rounded,
    group: '基础与词汇',
  ),
  AzNavItem(
    path: '/vocabulary',
    label: '趣味单词',
    icon: Icons.style_outlined,
    selectedIcon: Icons.style_rounded,
    group: '基础与词汇',
  ),
  AzNavItem(
    path: '/translator',
    label: '翻译对话',
    icon: Icons.translate_outlined,
    selectedIcon: Icons.translate_rounded,
    group: '基础与词汇',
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

/// 苹果极简通透自适应主壳：
/// - 桌面宽屏 (>= 880px)：macOS 风格云白通透侧栏 + 内容画布 + 底部悬浮播控坞
/// - 移动窄屏 (< 880px)：简洁顶栏 + 底部 5 Tab + 抽屉导航 + 悬浮播控坞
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
  }) {
    final icon = Icon(selected ? item.selectedIcon : item.icon, size: 20);
    if (item.path == '/profile' && hasUpdate) {
      return Badge(child: icon);
    }
    return icon;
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
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 880;
    final isExtended = width >= 1120;
    final currentItem = azNavItems[_selectedIndex];
    final theme = Theme.of(context);
    final isDark = AzTheme.isDark(context);

    if (isWide) {
      return Scaffold(
        backgroundColor: AzTheme.canvasColor(context),
        body: Row(
          children: [
            _AppleSidebar(
              extended: isExtended,
              selectedIndex: _selectedIndex,
              hasUpdate: hasUpdate,
              isDark: isDark,
              onSelect: (path) => context.go(path),
              onToggleTheme: () => _toggleTheme(ref, isDark),
            ),
            Expanded(
              child: Column(
                children: [
                  Expanded(child: child),
                  const GlobalMiniPlayer(),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Mobile layout
    final mobileSelected = _mobileTabIndices.indexOf(_selectedIndex);
    return Scaffold(
      backgroundColor: AzTheme.canvasColor(context),
      appBar: AppBar(
        title: Row(
          children: [
            const _BrandGlyph(size: 28),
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
                    const _BrandGlyph(size: 34),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AZ 英语学习',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'v$kAzAppVersion',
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
                _SidebarNavTile(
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
        surfaceTintColor: Colors.transparent,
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
            color: const Color(0xFF0D9488).withValues(alpha: 0.22),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'A',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.56,
          height: 1.0,
        ),
      ),
    );
  }
}

class _AppleSidebar extends StatelessWidget {
  const _AppleSidebar({
    required this.extended,
    required this.selectedIndex,
    required this.hasUpdate,
    required this.isDark,
    required this.onSelect,
    required this.onToggleTheme,
  });

  final bool extended;
  final int selectedIndex;
  final bool hasUpdate;
  final bool isDark;
  final ValueChanged<String> onSelect;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hairline = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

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
      width: extended ? 218 : 72,
      decoration: BoxDecoration(
        color: AzTheme.sidebarColor(context),
        border: Border(right: BorderSide(color: hairline, width: 1)),
      ),
      child: Column(
        children: [
          // 轻盈品牌头
          Padding(
            padding: EdgeInsets.fromLTRB(
              extended ? 18 : 0,
              20,
              extended ? 14 : 0,
              12,
            ),
            child: Row(
              mainAxisAlignment: extended
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                const _BrandGlyph(size: 32),
                if (extended) ...[
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AZ English',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          'v$kAzAppVersion · 英语学习',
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

          // 分组主导航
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
                      padding: const EdgeInsets.fromLTRB(10, 12, 10, 5),
                      child: Text(
                        group,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.75,
                          ),
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 8),
                  for (final (idx, item) in mainItems)
                    if (item.group == group)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: _SidebarNavTile(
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

          // 底部固定锚定：个人中心 + 浅色/深色外观切换
          Container(
            padding: EdgeInsets.fromLTRB(
              extended ? 12 : 10,
              10,
              extended ? 12 : 10,
              12,
            ),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: hairline, width: 1)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (profileIndex >= 0) ...[
                  _SidebarNavTile(
                    item: azNavItems[profileIndex],
                    extended: extended,
                    selected: profileIndex == selectedIndex,
                    hasUpdate: hasUpdate,
                    onTap: () => onSelect(azNavItems[profileIndex].path),
                  ),
                  const SizedBox(height: 4),
                ],
                Tooltip(
                  message: isDark ? '切换到浅色模式' : '切换到深色模式',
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
                                ? Icons.wb_sunny_outlined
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
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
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

class _SidebarNavTile extends StatefulWidget {
  const _SidebarNavTile({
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
  State<_SidebarNavTile> createState() => _SidebarNavTileState();
}

class _SidebarNavTileState extends State<_SidebarNavTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = AzTheme.isDark(context);

    final bgColor = widget.selected
        ? scheme.primary.withValues(alpha: isDark ? 0.20 : 0.10)
        : (_hovered
              ? scheme.onSurface.withValues(alpha: isDark ? 0.06 : 0.04)
              : Colors.transparent);

    final fgColor = widget.selected
        ? scheme.primary
        : (_hovered ? scheme.onSurface : scheme.onSurfaceVariant);

    final iconWidget = Icon(
      widget.selected ? widget.item.selectedIcon : widget.item.icon,
      size: 18.5,
      color: fgColor,
    );

    final tile = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          height: 36,
          padding: EdgeInsets.symmetric(horizontal: widget.extended ? 10 : 0),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: widget.extended
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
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
                          ? FontWeight.w600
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

    if (widget.extended) return tile;
    return Tooltip(message: widget.item.label, child: tile);
  }
}
