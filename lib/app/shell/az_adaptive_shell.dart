import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/az_audio_controller.dart';
import '../../core/update/app_update_service.dart';
import '../../core/widgets/global_mini_player.dart';
import '../theme/az_theme.dart';

class AzPrimaryTab {
  const AzPrimaryTab({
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

const List<AzPrimaryTab> azPrimaryTabs = [
  AzPrimaryTab(
    path: '/today',
    label: '今日',
    icon: Icons.today_outlined,
    selectedIcon: Icons.today_rounded,
  ),
  AzPrimaryTab(
    path: '/learn',
    label: '学习',
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book_rounded,
  ),
  AzPrimaryTab(
    path: '/words',
    label: '单词',
    icon: Icons.style_outlined,
    selectedIcon: Icons.style_rounded,
  ),
  AzPrimaryTab(
    path: '/exams',
    label: '真题',
    icon: Icons.assignment_outlined,
    selectedIcon: Icons.assignment_rounded,
  ),
  AzPrimaryTab(
    path: '/profile',
    label: '我的',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
  ),
];

/// 极简五栏底部导航主框架：今日 / 学习 / 单词 / 真题 / 我的
/// - 主视口克制留白、一屏一焦点；二级详情页（精听演讲、听力训练、设置）自动提供顶部返回栏
/// - 全局迷你播控条在播放音频或进入精听模块时自动显示，不打扰日常浏览
class AzAdaptiveShell extends ConsumerWidget {
  const AzAdaptiveShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  int get _activeTabIndex {
    if (location.startsWith('/learn') ||
        location.startsWith('/speeches') ||
        location.startsWith('/listening') ||
        location.startsWith('/phonetics') ||
        location.startsWith('/pos') ||
        location.startsWith('/grammar')) {
      return 1;
    }
    if (location.startsWith('/words')) return 2;
    if (location.startsWith('/exams')) return 3;
    if (location.startsWith('/profile') || location.startsWith('/settings')) {
      return 4;
    }
    return 0;
  }

  ({String title, String backPath, String backLabel})? get _subPageHeader {
    if (location.startsWith('/photo-words/result')) {
      return (title: '识词结果', backPath: '/today', backLabel: '返回今日');
    }
    if (location.startsWith('/photo-words/detail/')) {
      return (title: '拍照单词详情', backPath: '/photo-words', backLabel: '返回合集');
    }
    if (location.startsWith('/photo-words')) {
      return (title: '拍照单词', backPath: '/today', backLabel: '返回今日');
    }
    if (location.startsWith('/learn/level/')) {
      return (title: '学习关卡', backPath: '/learn', backLabel: '返回学习');
    }
    if (location.startsWith('/words/study')) {
      return (title: '单词卡', backPath: '/words', backLabel: '返回单词');
    }
    if (location.startsWith('/words/notebook')) {
      return (title: '生词本', backPath: '/words', backLabel: '返回单词');
    }
    if (location.startsWith('/speeches')) {
      return (title: '著名英语演讲 · 精听', backPath: '/learn', backLabel: '返回学习');
    }
    if (location.startsWith('/listening')) {
      return (title: '缓慢听力 · 精听', backPath: '/learn', backLabel: '返回学习');
    }
    if (location.startsWith('/settings')) {
      return (title: '设置', backPath: '/profile', backLabel: '返回我的');
    }
    if (location.startsWith('/phonetics')) {
      return (title: '字母与音标', backPath: '/learn', backLabel: '返回学习');
    }
    if (location.startsWith('/pos')) {
      return (title: '八大词性', backPath: '/learn', backLabel: '返回学习');
    }
    if (location.startsWith('/grammar')) {
      return (title: '系统语法', backPath: '/learn', backLabel: '返回学习');
    }
    if (location.startsWith('/translator')) {
      return (title: '翻译与对话', backPath: '/today', backLabel: '返回今日');
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUpdate = ref.watch(appUpdateProvider).hasUpdate;
    final hasAudioTrack = ref.watch(
      azAudioProvider.select((state) => state.hasTrack),
    );
    final showMiniPlayer =
        !location.startsWith('/words/study') &&
        !location.startsWith('/learn/level/') &&
        !location.startsWith('/photo-words') &&
        (hasAudioTrack ||
            location.startsWith('/speeches') ||
            location.startsWith('/listening'));
    final subHeader = _subPageHeader;
    final activeIdx = _activeTabIndex;

    return Scaffold(
      backgroundColor: AzTheme.canvasColor(context),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (subHeader != null)
              _SubPageBackBar(
                title: subHeader.title,
                backLabel: subHeader.backLabel,
                onBack: () => context.go(subHeader.backPath),
              ),
            Expanded(child: child),
            if (showMiniPlayer) const GlobalMiniPlayer(dockedInStage: true),
          ],
        ),
      ),
      bottomNavigationBar: _AzBottomNavBar(
        selectedIndex: activeIdx,
        hasUpdate: hasUpdate,
        onSelect: (index) => context.go(azPrimaryTabs[index].path),
      ),
    );
  }
}

class _SubPageBackBar extends StatelessWidget {
  const _SubPageBackBar({
    required this.title,
    required this.backLabel,
    required this.onBack,
  });

  final String title;
  final String backLabel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AzTheme.cardSurfaceColor(context),
        border: Border(
          bottom: BorderSide(color: AzTheme.subtleBorderColor(context)),
        ),
      ),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: Text(backLabel),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AzBottomNavBar extends StatelessWidget {
  const _AzBottomNavBar({
    required this.selectedIndex,
    required this.hasUpdate,
    required this.onSelect,
  });

  final int selectedIndex;
  final bool hasUpdate;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final accent = AzTheme.brandAccent(context);

    return Container(
      decoration: BoxDecoration(
        color: AzTheme.cardSurfaceColor(context),
        border: Border(
          top: BorderSide(color: AzTheme.subtleBorderColor(context)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SizedBox(
              height: 64,
              child: Row(
                children: [
                  for (var i = 0; i < azPrimaryTabs.length; i++)
                    Expanded(
                      child: _BottomNavTabItem(
                        tab: azPrimaryTabs[i],
                        selected: i == selectedIndex,
                        showUpdateDot: i == 4 && hasUpdate,
                        accent: accent,
                        onTap: () => onSelect(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavTabItem extends StatefulWidget {
  const _BottomNavTabItem({
    required this.tab,
    required this.selected,
    required this.showUpdateDot,
    required this.accent,
    required this.onTap,
  });

  final AzPrimaryTab tab;
  final bool selected;
  final bool showUpdateDot;
  final Color accent;
  final VoidCallback onTap;

  @override
  State<_BottomNavTabItem> createState() => _BottomNavTabItemState();
}

class _BottomNavTabItemState extends State<_BottomNavTabItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.selected
        ? widget.accent
        : (_hovered
              ? Theme.of(context).colorScheme.onSurface
              : AzTheme.mutedTextColor(context));

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  widget.selected ? widget.tab.selectedIcon : widget.tab.icon,
                  size: 22,
                  color: color,
                ),
                if (widget.showUpdateDot)
                  Positioned(
                    right: -4,
                    top: -2,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: widget.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              widget.tab.label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: widget.selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
