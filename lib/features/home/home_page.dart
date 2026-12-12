import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';
import '../../data/db/content_db.dart';
import '../../data/db/database_providers.dart';
import 'widgets/daily_word_card.dart';
import 'widgets/module_bento_card.dart';
import 'widgets/voice_lab_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key, this.initialFocusTts = false});

  final bool initialFocusTts;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(contentStatsProvider);

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(28, 12, 28, 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. 首屏主舞台：左「今日编辑词卡 (60%)」+ 右「Voice Lab 试听台 (40%)」
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 820) {
                    return const IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(flex: 6, child: DailyWordCard()),
                          SizedBox(width: 20),
                          Expanded(flex: 4, child: VoiceLabCard()),
                        ],
                      ),
                    );
                  }
                  return const Column(
                    children: [
                      DailyWordCard(),
                      SizedBox(height: 16),
                      VoiceLabCard(),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),

              // 2. 四步系统学习路径（单排 4 列，在 1280x720 首屏完整呈现，零裁切零拥挤）
              statsAsync.when(
                loading: () => Container(
                  height: 116,
                  decoration: AzTheme.floatingCardDecoration(context),
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                error: (err, _) => Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AzTheme.floatingCardDecoration(context),
                  child: Text('学习路径加载失败：$err'),
                ),
                data: (stats) => _buildLearningPathStrip(context, stats),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLearningPathStrip(BuildContext context, ContentStats stats) {
    final steps = [
      (
        '01',
        '音标与发音',
        '${stats.letterCount} 字母 · ${stats.ipaCount} 国际音标',
        Icons.record_voice_over_outlined,
        '/phonetics',
      ),
      (
        '02',
        '词性与语法',
        '${stats.posCount} 大词性 · ${stats.grammarCount} 章语法',
        Icons.menu_book_outlined,
        '/grammar',
      ),
      (
        '03',
        '词汇与翻译',
        '${stats.wordCount} 张词卡 · DeepSeek 陪练',
        Icons.style_outlined,
        '/vocabulary',
      ),
      (
        '04',
        '演讲与精听',
        '${stats.speechCount} 篇演讲 · ${stats.blogCount} 篇博客',
        Icons.headphones_outlined,
        '/speeches',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 820) {
          return Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0) const SizedBox(width: 16),
                Expanded(
                  child: ModuleBentoCard(
                    stepNumber: steps[i].$1,
                    title: steps[i].$2,
                    subtitle: steps[i].$3,
                    icon: steps[i].$4,
                    onTap: () => context.go(steps[i].$5),
                  ),
                ),
              ],
            ],
          );
        }
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: constraints.maxWidth >= 500 ? 2 : 1,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: constraints.maxWidth >= 500 ? 2.1 : 3.2,
          ),
          itemCount: steps.length,
          itemBuilder: (context, i) => ModuleBentoCard(
            stepNumber: steps[i].$1,
            title: steps[i].$2,
            subtitle: steps[i].$3,
            icon: steps[i].$4,
            onTap: () => context.go(steps[i].$5),
          ),
        );
      },
    );
  }
}
