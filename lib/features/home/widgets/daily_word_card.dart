import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/content_db.dart';
import '../../../data/db/database_providers.dart';

/// 杂志编辑风「今日词卡」：Georgia 衬线词头 + 翡翠青音标 + 左侧竖线记忆法引语 + 墨黑朗读胶囊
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
    final accent = AzTheme.brandAccent(context);

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: AzTheme.floatingCardDecoration(context, radius: 26),
      child: wordsAsync.when(
        loading: () => const SizedBox(
          height: 260,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
        error: (e, _) => Text('词卡加载失败：$e'),
        data: (words) {
          if (words.isEmpty) {
            return const SizedBox(
              height: 260,
              child: Center(child: Text('暂无精选词条')),
            );
          }
          final safeIdx = _index % words.length;
          final w = words[safeIdx];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 顶部杂志眉标 + 极简翻页器
              Row(
                children: [
                  Text(
                    'WORD OF THE DAY',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: accent,
                    ),
                  ),
                  if (w.level.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        '·',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ),
                    Text(
                      w.level,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const Spacer(),
                  _PagerDotButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    tooltip: '上一个词',
                    onTap: () => setState(
                      () => _index = (safeIdx - 1 + words.length) % words.length,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '${(safeIdx + 1).toString().padLeft(2, '0')} / ${words.length.toString().padLeft(2, '0')}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  _PagerDotButton(
                    icon: Icons.arrow_forward_ios_rounded,
                    tooltip: '下一个词',
                    onTap: () => setState(
                      () => _index = (safeIdx + 1) % words.length,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 衬线大词头 + 音标
              Wrap(
                spacing: 14,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  Text(
                    w.word,
                    style: AzTheme.editorialWordStyle(context, fontSize: 44),
                  ),
                  if (w.phoneticUs.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        w.phoneticUs,
                        style: AzTheme.ipaTextStyle(context, fontSize: 16),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 16),

              // 中英释义（高对比清晰层级）
              Text(
                w.cnDefinition,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 16.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                w.enDefinition,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.55,
                  fontSize: 13.5,
                ),
              ),

              // 去盒化的左侧细线记忆引语（取代套娃灰色方块）
              if (w.funMnemonic.isNotEmpty) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.only(left: 14, top: 2, bottom: 2),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: accent.withValues(alpha: 0.55),
                        width: 2.5,
                      ),
                    ),
                  ),
                  child: Text(
                    w.funMnemonic,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurface.withValues(alpha: 0.85),
                      height: 1.55,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 22),

              // 底部极简墨黑朗读控制栏
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: _speaking
                        ? null
                        : () => _speakWord(w, isUk: false),
                    icon: const Icon(Icons.volume_up_rounded, size: 17),
                    label: const Text('美音朗读'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _speaking
                        ? null
                        : () => _speakWord(w, isUk: true),
                    icon: const Icon(Icons.record_voice_over_rounded, size: 16),
                    label: Text(
                      w.phoneticUk.isNotEmpty ? '英音 ${w.phoneticUk}' : '英音朗读',
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PagerDotButton extends StatelessWidget {
  const _PagerDotButton({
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
            size: 12,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
