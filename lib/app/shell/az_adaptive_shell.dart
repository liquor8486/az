import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/az_audio_controller.dart';
import '../../core/study/study_session_timer.dart';
import '../../core/update/app_update_service.dart';
import '../../core/widgets/global_mini_player.dart';
import '../../data/db/user_db.dart';
import '../../features/profile/providers/profile_providers.dart';
import '../theme/az_theme.dart';

class AzNavEntry {
  const AzNavEntry({required this.path, required this.label});

  final String path;
  final String label;
}

/// Android 窄屏底部纯文字五栏导航（无图标）
const List<AzNavEntry> azMobileNavTabs = [
  AzNavEntry(path: '/today', label: '今日'),
  AzNavEntry(path: '/learn', label: '学习'),
  AzNavEntry(path: '/words', label: '单词'),
  AzNavEntry(path: '/exams', label: '真题'),
  AzNavEntry(path: '/profile', label: '我的'),
];

/// Windows 宽屏左侧纯文字导航栏（含拍照合集）
const List<AzNavEntry> azDesktopNavItems = [
  AzNavEntry(path: '/today', label: '今日'),
  AzNavEntry(path: '/learn', label: '学习'),
  AzNavEntry(path: '/words', label: '单词'),
  AzNavEntry(path: '/exams', label: '真题'),
  AzNavEntry(path: '/photo-words', label: '拍照合集'),
  AzNavEntry(path: '/profile', label: '我的'),
];

/// 墨蓝编辑风自适应导航主框架：
/// - Windows 宽屏（>= 840px）：左侧纯文字导航栏（顶部 AZ. 衬线标志，中间纯文字导航 + 墨蓝加粗圆点，底部打卡与累计小字），右侧内容区大留白
/// - Android 窄屏（< 840px）：单列内容 + 底部纯文字导航栏（顶部分隔细线，当前页墨蓝加粗加圆点，无图标）
class AzAdaptiveShell extends ConsumerWidget {
  const AzAdaptiveShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  static const double wideBreakpoint = 840;

  int get _activeMobileIndex {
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

  int get _activeDesktopIndex {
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
    if (location.startsWith('/photo-words')) return 4;
    if (location.startsWith('/profile') || location.startsWith('/settings')) {
      return 5;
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
    final isWide = MediaQuery.sizeOf(context).width >= wideBreakpoint;
    final hasUpdate = ref.watch(appUpdateProvider).hasUpdate;
    final stats =
        ref.watch(userLearningStatsProvider).asData?.value ??
        UserLearningStats.empty;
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

    // 宽屏下「拍照合集」本身已在左侧一级导航中，顶栏仅在二级详情/结果页展示返回栏
    final rawSubHeader = _subPageHeader;
    final subHeader = (isWide && location == '/photo-words')
        ? null
        : rawSubHeader;

    final contentColumn = Column(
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
    );

    if (isWide) {
      return Scaffold(
        backgroundColor: AzTheme.canvasColor(context),
        body: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DesktopTextSidebar(
                selectedIndex: _activeDesktopIndex,
                hasUpdate: hasUpdate,
                stats: stats,
                onSelect: (index) => context.go(azDesktopNavItems[index].path),
              ),
              Expanded(child: contentColumn),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AzTheme.canvasColor(context),
      body: SafeArea(bottom: false, child: contentColumn),
      bottomNavigationBar: _MobileTextBottomNavBar(
        selectedIndex: _activeMobileIndex,
        hasUpdate: hasUpdate,
        onSelect: (index) => context.go(azMobileNavTabs[index].path),
      ),
    );
  }
}

/// 顶部衬线品牌标志「AZ.」（句点墨蓝）
class AzBrandMark extends StatelessWidget {
  const AzBrandMark({super.key, this.fontSize = 26});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final inkBlue = AzTheme.brandAccent(context);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'AZ',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontFamilyFallback: AzTheme.editorialSerifFallback,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
              height: 1,
              color: scheme.onSurface,
            ),
          ),
          TextSpan(
            text: '.',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontFamilyFallback: AzTheme.editorialSerifFallback,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              height: 1,
              color: inkBlue,
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopTextSidebar extends StatelessWidget {
  const _DesktopTextSidebar({
    required this.selectedIndex,
    required this.hasUpdate,
    required this.stats,
    required this.onSelect,
  });

  final int selectedIndex;
  final bool hasUpdate;
  final UserLearningStats stats;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final inkBlue = AzTheme.brandAccent(context);
    final hairline = AzTheme.subtleBorderColor(context);
    final weakText = AzTheme.mutedTextColor(context);
    final secondaryText = AzTheme.secondaryTextColor(context);

    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: AzTheme.canvasColor(context),
        border: Border(right: BorderSide(color: hairline, width: 1)),
      ),
      padding: const EdgeInsets.fromLTRB(28, 30, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AzBrandMark(fontSize: 28),
          const SizedBox(height: 36),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < azDesktopNavItems.length; i++)
                    _DesktopNavItem(
                      label: azDesktopNavItems[i].label,
                      selected: i == selectedIndex,
                      showUpdateDot: i == azDesktopNavItems.length - 1 && hasUpdate,
                      accent: inkBlue,
                      onTap: () => onSelect(i),
                    ),
                ],
              ),
            ),
          ),
          Divider(height: 24, thickness: 1, color: hairline),
          Text(
            '连续打卡 ${stats.currentStreakDays} 天',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: secondaryText,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '累计 ${stats.totalLearnedWordCount} 词 · ${formatStudyDurationFull(stats.totalStudySeconds)}',
            style: TextStyle(
              fontSize: 12,
              color: weakText,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopNavItem extends StatefulWidget {
  const _DesktopNavItem({
    required this.label,
    required this.selected,
    required this.showUpdateDot,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool showUpdateDot;
  final Color accent;
  final VoidCallback onTap;

  @override
  State<_DesktopNavItem> createState() => _DesktopNavItemState();
}

class _DesktopNavItemState extends State<_DesktopNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final textColor = widget.selected
        ? widget.accent
        : (_hovered
              ? Theme.of(context).colorScheme.onSurface
              : AzTheme.secondaryTextColor(context));

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              SizedBox(
                width: 14,
                child: widget.selected
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: widget.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    : null,
              ),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: widget.selected ? FontWeight.w700 : FontWeight.w400,
                  color: textColor,
                ),
              ),
              if (widget.showUpdateDot && !widget.selected) ...[
                const SizedBox(width: 6),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AzTheme.accentGold(context),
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

class _MobileTextBottomNavBar extends StatelessWidget {
  const _MobileTextBottomNavBar({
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
        color: AzTheme.canvasColor(context),
        border: Border(
          top: BorderSide(color: AzTheme.subtleBorderColor(context), width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              for (var i = 0; i < azMobileNavTabs.length; i++)
                Expanded(
                  child: _MobileTextTabItem(
                    label: azMobileNavTabs[i].label,
                    selected: i == selectedIndex,
                    showUpdateDot: i == azMobileNavTabs.length - 1 && hasUpdate,
                    accent: accent,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileTextTabItem extends StatelessWidget {
  const _MobileTextTabItem({
    required this.label,
    required this.selected,
    required this.showUpdateDot,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool showUpdateDot;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? accent : AzTheme.secondaryTextColor(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: color,
                ),
              ),
              if (showUpdateDot && !selected) ...[
                const SizedBox(width: 4),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AzTheme.accentGold(context),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 5),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: selected ? accent : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ],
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
        color: AzTheme.canvasColor(context),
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
