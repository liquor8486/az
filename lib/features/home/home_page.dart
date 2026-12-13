import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design/az_kit.dart';
import '../../data/db/content_db.dart';
import '../../data/db/database_providers.dart';
import 'widgets/daily_word_card.dart';
import 'widgets/home_speech_spotlight.dart';
import 'widgets/module_bento_card.dart';
import 'widgets/voice_lab_card.dart';

/// 旗舰编辑风首页工作台：
/// - 第一行：今日精研词卡（含例句试听与生词本联动）+ 声学语音试听室（含实时频谱示波窗）
/// - 第二行：经典演讲双语精听精选 + 2x2 体系化学习课程矩阵
class HomePage extends ConsumerWidget {
  const HomePage({super.key, this.initialFocusTts = false});

  final bool initialFocusTts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(contentStatsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 11, 16, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1140),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 820;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isWide)
                    const IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(flex: 58, child: DailyWordCard()),
                          SizedBox(width: 12),
                          Expanded(flex: 42, child: VoiceLabCard()),
                        ],
                      ),
                    )
                  else ...[
                    const DailyWordCard(),
                    const SizedBox(height: 12),
                    const VoiceLabCard(),
                  ],

                  const SizedBox(height: 12),

                  if (isWide)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Expanded(
                            flex: 54,
                            child: HomeSpeechSpotlightCard(),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 46,
                            child: _buildMatrix(context, statsAsync),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    const HomeSpeechSpotlightCard(),
                    const SizedBox(height: 12),
                    _buildMatrix(context, statsAsync),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMatrix(
    BuildContext context,
    AsyncValue<ContentStats> statsAsync,
  ) {
    return statsAsync.when(
      loading: () => const AzSurfaceCard(
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (e, _) => AzSurfaceCard(child: Text('课程矩阵加载失败：$e')),
      data: (s) {
        final items = [
          (
            '01',
            '字母与国际音标',
            '口型舌位要领 · 双语例词跟读',
            '${s.totalPhonetics} 音素',
            Icons.graphic_eq_rounded,
            '/phonetics',
          ),
          (
            '02',
            '八大词性与语法',
            '句法骨架速查 · 章节打卡',
            '${s.posCount + s.grammarCount} 专题',
            Icons.menu_book_outlined,
            '/grammar',
          ),
          (
            '03',
            '趣味词库与 AI 精译',
            '词根联想 · DeepSeek 句型剖析',
            '${s.wordCount} 核心词',
            Icons.translate_rounded,
            '/vocabulary',
          ),
          (
            '04',
            '缓慢听力与精读专栏',
            '0.70x 原调慢听 · 方法论文章',
            '${s.speechCount + s.blogCount} 篇目',
            Icons.hearing_rounded,
            '/listening',
          ),
        ];

        return Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _tile(context, items[0])),
                  const SizedBox(width: 12),
                  Expanded(child: _tile(context, items[1])),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _tile(context, items[2])),
                  const SizedBox(width: 12),
                  Expanded(child: _tile(context, items[3])),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _tile(
    BuildContext context,
    (String, String, String, String, IconData, String) item,
  ) {
    return ModuleBentoCard(
      stepNumber: item.$1,
      title: item.$2,
      subtitle: item.$3,
      metric: item.$4,
      icon: item.$5,
      onTap: () => context.go(item.$6),
    );
  }
}
