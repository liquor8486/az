import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/content_db.dart';
import '../../../data/db/database_providers.dart';

/// 首页首屏「今日精选词卡」：直接读取预置词库，支持翻页浏览与美/英音一键朗读
class DailyWordCard extends ConsumerStatefulWidget {
  const DailyWordCard({super.key});

  @override
  ConsumerState<DailyWordCard> createState() => _DailyWordCardState();
}

class _DailyWordCardState extends ConsumerState<DailyWordCard> {
  int _index = 0;
  bool _speaking = false;

  Future<void> _speakWord(Word word, {required bool isUk}) async {
    if (_speaking) return;
    setState(() => _speaking = true);
    try {
      await ref
          .read(azTtsServiceProvider)
          .speak(
            text: word.word,
            voice: isUk ? 'en-GB-SoniaNeural' : 'en-US-JennyNeural',
            title: '${word.word} · ${word.cnDefinition}',
            moduleType: 'home_word',
          );
    } finally {
      if (mounted) setState(() => _speaking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wordsAsync = ref.watch(featuredWordsProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AzTheme.floatingCardDecoration(context, radius: 22),
      child: wordsAsync.when(
        loading: () => const SizedBox(
          height: 220,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
        error: (e, _) => Text('词卡加载失败：$e'),
        data: (words) {
          if (words.isEmpty) {
            return const SizedBox(
              height: 220,
              child: Center(child: Text('暂无精选词条')),
            );
          }
          final safeIdx = _index % words.length;
          final w = words[safeIdx];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 顶部眉标与翻页控件
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '今日精选词卡',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  if (w.level.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AzTheme.elevatedSurfaceColor(context),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        w.level,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  _PagerIconButton(
                    icon: Icons.chevron_left_rounded,
                    tooltip: '上一个词',
                    onTap: () => setState(
                      () => _index = (safeIdx - 1 + words.length) % words.length,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '${safeIdx + 1} / ${words.length}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  _PagerIconButton(
                    icon: Icons.chevron_right_rounded,
                    tooltip: '下一个词',
                    onTap: () => setState(
                      () => _index = (safeIdx + 1) % words.length,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // 大字英文词头 + 音标 + 美/英音一键朗读
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    w.word,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.9,
                      height: 1.1,
                    ),
                  ),
                  if (w.phoneticUs.isNotEmpty)
                    Text(
                      w.phoneticUs,
                      style: AzTheme.ipaTextStyle(context, fontSize: 15),
                    ),
                ],
              ),

              const SizedBox(height: 12),

              // 朗读按钮条
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: _speaking
                        ? null
                        : () => _speakWord(w, isUk: false),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.volume_up_rounded, size: 16),
                    label: const Text('美音朗读'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _speaking
                        ? null
                        : () => _speakWord(w, isUk: true),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.record_voice_over_rounded, size: 15),
                    label: Text(
                      w.phoneticUk.isNotEmpty ? '英音 ${w.phoneticUk}' : '英音朗读',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 中英释义
              Text(
                w.cnDefinition,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                w.enDefinition,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),

              if (w.funMnemonic.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AzTheme.elevatedSurfaceColor(context),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 17,
                        color: AzTheme.warmAmber,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          w.funMnemonic,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurface,
                            height: 1.45,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _PagerIconButton extends StatelessWidget {
  const _PagerIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AzTheme.elevatedSurfaceColor(context),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 18,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
