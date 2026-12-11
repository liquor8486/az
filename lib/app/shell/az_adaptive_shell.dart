import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/update/app_update_service.dart';
import '../../core/widgets/global_mini_player.dart';

class AzNavItem {
  const AzNavItem({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const List<AzNavItem> azNavItems = [
  AzNavItem(
    path: '/home',
    label: '首页',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard_rounded,
  ),
  AzNavItem(
    path: '/phonetics',
    label: '字母音标',
    icon: Icons.record_voice_over_outlined,
    selectedIcon: Icons.record_voice_over_rounded,
  ),
  AzNavItem(
    path: '/pos',
    label: '词性',
    icon: Icons.category_outlined,
    selectedIcon: Icons.category_rounded,
  ),
  AzNavItem(
    path: '/grammar',
    label: '语法',
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book_rounded,
  ),
  AzNavItem(
    path: '/vocabulary',
    label: '单词',
    icon: Icons.style_outlined,
    selectedIcon: Icons.style_rounded,
  ),
  AzNavItem(
    path: '/translator',
    label: '句子翻译',
    icon: Icons.translate_outlined,
    selectedIcon: Icons.translate_rounded,
  ),
  AzNavItem(
    path: '/speeches',
    label: '著名演讲',
    icon: Icons.campaign_outlined,
    selectedIcon: Icons.campaign_rounded,
  ),
  AzNavItem(
    path: '/listening',
    label: '听力中心',
    icon: Icons.headphones_outlined,
    selectedIcon: Icons.headphones_rounded,
  ),
  AzNavItem(
    path: '/blog',
    label: '学习博客',
    icon: Icons.article_outlined,
    selectedIcon: Icons.article_rounded,
  ),
  AzNavItem(
    path: '/profile',
    label: '个人中心',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
  ),
];

/// 自适应主壳：
/// - Windows 桌面/宽屏 (>= 880px): 左侧 NavigationRail + 内容区 + 底部全局迷你播放器
/// - Android / iOS 移动端 (< 880px): 底部核心 5 Tab + 抽屉全模块导航 + 底部全局迷你播放器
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

  Widget _buildNavIcon(AzNavItem item, {required bool selected, required bool hasUpdate}) {
    final icon = Icon(selected ? item.selectedIcon : item.icon);
    if (item.path == '/profile' && hasUpdate) {
      return Badge(child: icon);
    }
    return icon;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUpdate = ref.watch(appUpdateProvider).hasUpdate;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 880;
    final isExtended = width >= 1220;
    final currentItem = azNavItems[_selectedIndex];
    final theme = Theme.of(context);

    if (isWide) {
      return Scaffold(
        body: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  NavigationRail(
                    extended: isExtended,
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (idx) =>
                        context.go(azNavItems[idx].path),
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'AZ',
                              style: TextStyle(
                                color: theme.colorScheme.onPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          if (isExtended) ...[
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'AZ English',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '从 A 到 Z 学好英语',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    destinations: azNavItems
                        .map(
                          (item) => NavigationRailDestination(
                            icon: _buildNavIcon(
                              item,
                              selected: false,
                              hasUpdate: hasUpdate,
                            ),
                            selectedIcon: _buildNavIcon(
                              item,
                              selected: true,
                              hasUpdate: hasUpdate,
                            ),
                            label: Text(item.label),
                          ),
                        )
                        .toList(),
                  ),
                  const VerticalDivider(width: 1),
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
      appBar: AppBar(title: Text('AZ · ${currentItem.label}')),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  child: const Text(
                    'AZ',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                title: const Text(
                  'AZ 英语学习',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('全平台同步学习框架'),
              ),
              const Divider(),
              for (var i = 0; i < azNavItems.length; i++)
                ListTile(
                  selected: i == _selectedIndex,
                  leading: Icon(
                    i == _selectedIndex
                        ? azNavItems[i].selectedIcon
                        : azNavItems[i].icon,
                  ),
                  title: Text(azNavItems[i].label),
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
