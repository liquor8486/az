import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/shell/az_adaptive_shell.dart';
import '../../app/theme/az_theme.dart';

/// 苹果式极简占位页（真题等规划中模块）
class TabPlaceholderPage extends StatelessWidget {
  const TabPlaceholderPage({
    super.key,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.sizeOf(context).width >= AzAdaptiveShell.wideBreakpoint;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        isWide ? 48 : 20,
        isWide ? 34 : 20,
        isWide ? 48 : 20,
        36,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('规划中', style: AzTheme.pageKickerStyle(context)),
              const SizedBox(height: 4),
              Text(
                title,
                style: AzTheme.pageTitleStyle(
                  context,
                  fontSize: isWide ? 34 : 32,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: AzTheme.appleCardDecoration(context),
                child: Text(
                  description,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.65,
                    color: AzTheme.secondaryTextColor(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 兼容保留的精听引导占位页
class LearnPlaceholderPage extends StatelessWidget {
  const LearnPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hairline = AzTheme.subtleBorderColor(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('精听', style: AzTheme.pageKickerStyle(context)),
              const SizedBox(height: 4),
              Text('学习', style: AzTheme.pageTitleStyle(context)),
              const SizedBox(height: 20),
              Container(
                decoration: AzTheme.appleCardDecoration(context),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _LearnEntryRow(
                      title: '著名英语演讲 · 精听',
                      subtitle: '经典双语演讲原文、逐句时间轴跟读与单句循环',
                      onTap: () => context.go('/speeches'),
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 22,
                      endIndent: 22,
                      color: hairline,
                    ),
                    _LearnEntryRow(
                      title: '缓慢听力训练 · 精听',
                      subtitle: '0.5x–2.0x 变速不变调三步精听与连读拆解',
                      onTap: () => context.go('/listening'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '系统化学习关卡正在整理中，当前可先进入上方精听演讲与缓慢听力训练。',
                style: TextStyle(
                  fontSize: 13.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LearnEntryRow extends StatefulWidget {
  const _LearnEntryRow({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  State<_LearnEntryRow> createState() => _LearnEntryRowState();
}

class _LearnEntryRowState extends State<_LearnEntryRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final weakText = AzTheme.mutedTextColor(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          color: _hovered
              ? (AzTheme.isDark(context)
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.black.withValues(alpha: 0.02))
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: TextStyle(fontSize: 13, color: weakText),
                    ),
                  ],
                ),
              ),
              Text(
                '›',
                style: TextStyle(fontSize: 18, height: 1, color: weakText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
