import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';

/// 极简占位页（标题 + 一句说明），供「单词」「真题」首版骨架使用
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
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                description,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.65,
                  color: AzTheme.secondaryTextColor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 「学习」占位页：大标题 + 一句说明，并承接从旧导航迁入的「演讲（精听）」与「缓慢听力」入口
class LearnPlaceholderPage extends StatelessWidget {
  const LearnPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '学习',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '系统化学习关卡正在整理中，当前可先进入下方精听演讲与缓慢听力训练。',
                style: TextStyle(
                  fontSize: 15.5,
                  height: 1.6,
                  color: AzTheme.secondaryTextColor(context),
                ),
              ),
              const SizedBox(height: 36),
              Text(
                '精听',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: AzTheme.cardSurfaceColor(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AzTheme.subtleBorderColor(context)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _LearnEntryRow(
                      title: '著名英语演讲 · 精听',
                      subtitle: '经典双语演讲原文、逐句时间轴跟读与单句循环',
                      icon: Icons.record_voice_over_outlined,
                      onTap: () => context.go('/speeches'),
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 56,
                      color: AzTheme.subtleBorderColor(context),
                    ),
                    _LearnEntryRow(
                      title: '缓慢听力训练 · 精听',
                      subtitle: '0.5x–2.0x 变速不变调三步精听与连读拆解',
                      icon: Icons.hearing_rounded,
                      onTap: () => context.go('/listening'),
                    ),
                  ],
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
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_LearnEntryRow> createState() => _LearnEntryRowState();
}

class _LearnEntryRowState extends State<_LearnEntryRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          color: _hovered
              ? AzTheme.elevatedSurfaceColor(context)
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Row(
            children: [
              Icon(
                widget.icon,
                size: 21,
                color: AzTheme.brandAccent(context),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.subtitle,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AzTheme.mutedTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AzTheme.mutedTextColor(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
