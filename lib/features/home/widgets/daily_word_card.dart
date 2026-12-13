import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/design/az_kit.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/content_db.dart';
import '../../../data/db/database_providers.dart';

/// 旗舰编辑风「今日精研词卡」：Georgia 词头 + 音标试听键帽 + 趣味记忆/词根双切 + 真实例句一键朗读 + 生词本联动
class DailyWordCard extends ConsumerStatefulWidget {
  const DailyWordCard({super.key});

  @override
  ConsumerState<DailyWordCard> createState() => _DailyWordCardState();
}

class _DailyWordCardState extends ConsumerState<DailyWordCard> {
  int _index = 0;
  bool _showRootsTab = false;
  bool _speaking = false;

  List<String> _parsePosTags(String rawJson) {
    try {
      final list = jsonDecode(rawJson) as List<dynamic>;
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _speakText({
    required String text,
    required String title,
    required bool isUk,
    required String wordKey,
  }) async {
    if (_speaking) return;
    setState(() => _speaking = true);
    try {
      await ref
          .read(azTtsServiceProvider)
          .speak(
            text: text,
            voice: isUk ? 'en-GB-SoniaNeural' : 'en-US-JennyNeural',
            title: title,
            moduleType: 'home_word',
          );
      await ref
          .read(userDbProvider)
          .logLearningEvent(
            moduleType: 'vocabulary',
            targetId: wordKey,
            action: 'listen',
            durationSec: 15,
          );
    } finally {
      if (mounted) setState(() => _speaking = false);
    }
  }

  Future<void> _toggleFavorite(Word w, bool currentlyFav) async {
    await ref
        .read(userDbProvider)
        .upsertWordProgress(
          wordKey: w.word,
          isFavorite: !currentlyFav,
        );
  }

  Future<void> _cycleMastery(Word w, String currentStatus) async {
    final nextStatus = currentStatus == 'mastered' ? 'learning' : 'mastered';
    await ref
        .read(userDbProvider)
        .upsertWordProgress(
          wordKey: w.word,
          status: nextStatus,
          familiarity: nextStatus == 'mastered' ? 5 : 3,
        );
    await ref
        .read(userDbProvider)
        .logLearningEvent(
          moduleType: 'vocabulary',
          targetId: w.word.toLowerCase(),
          action: nextStatus,
          durationSec: 20,
        );
  }

  @override
  Widget build(BuildContext context) {
    final wordsAsync = ref.watch(featuredWordsProvider);
    final progressMap =
        ref.watch(allWordProgressMapProvider).asData?.value ?? const {};
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    return AzSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: wordsAsync.when(
        loading: () => const SizedBox(
          height: 250,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
        error: (e, _) => Text('词卡加载失败：$e'),
        data: (words) {
          if (words.isEmpty) {
            return const SizedBox(
              height: 250,
              child: Center(child: Text('暂无精选词条')),
            );
          }
          final safeIdx = _index % words.length;
          final w = words[safeIdx];
          final posTags = _parsePosTags(w.posTagsJson);
          final progress = progressMap[w.word.toLowerCase()];
          final isFav = progress?.isFavorite ?? false;
          final status = progress?.status ?? 'new';
          final examplesAsync = ref.watch(wordExamplesProvider(w.id));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. 眉标 + 等级词性徽章 + 收藏/掌握 + 翻页器
              Row(
                children: [
                  const AzEyebrow(text: 'DAILY LEXICON', accentDot: true),
                  const SizedBox(width: 8),
                  if (w.level.isNotEmpty)
                    AzBadge(label: w.level, tone: AzBadgeTone.accent),
                  for (final pos in posTags) ...[
                    const SizedBox(width: 5),
                    AzBadge(label: pos),
                  ],
                  const Spacer(),
                  Tooltip(
                    message: isFav ? '已加入生词本' : '加入生词本（跨端同步）',
                    child: InkWell(
                      onTap: () => _toggleFavorite(w, isFav),
                      borderRadius: BorderRadius.circular(7),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isFav
                              ? AzTheme.warmAmber.withValues(alpha: 0.14)
                              : AzTheme.elevatedSurfaceColor(context),
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(
                            color: isFav
                                ? AzTheme.warmAmber.withValues(alpha: 0.4)
                                : AzTheme.subtleBorderColor(context),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          isFav
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 15.5,
                          color: isFav
                              ? AzTheme.warmAmber
                              : AzTheme.mutedTextColor(context),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  AzKeycapButton(
                    compact: true,
                    variant: status == 'mastered'
                        ? AzButtonVariant.accent
                        : AzButtonVariant.secondary,
                    icon: status == 'mastered'
                        ? Icons.check_circle_rounded
                        : Icons.check_circle_outline_rounded,
                    label: status == 'mastered' ? '已掌握' : '标记掌握',
                    onPressed: () => _cycleMastery(w, status),
                  ),
                  const SizedBox(width: 10),
                  _MiniIconKeycap(
                    icon: Icons.chevron_left_rounded,
                    tooltip: '上一个词',
                    onTap: () => setState(
                      () => _index = (safeIdx - 1 + words.length) % words.length,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: Text(
                      '${(safeIdx + 1).toString().padLeft(2, '0')}/${words.length.toString().padLeft(2, '0')}',
                      style: AzTheme.monoMetricStyle(context, fontSize: 11),
                    ),
                  ),
                  _MiniIconKeycap(
                    icon: Icons.chevron_right_rounded,
                    tooltip: '下一个词',
                    onTap: () => setState(
                      () => _index = (safeIdx + 1) % words.length,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // 2. 衬线词头 + 美/英音标直点键帽
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    w.word,
                    style: AzTheme.editorialWordStyle(context, fontSize: 32),
                  ),
                  _PhoneticPillButton(
                    tag: 'US',
                    ipa: w.phoneticUs.isNotEmpty ? w.phoneticUs : '/美音/',
                    onTap: () => _speakText(
                      text: w.word,
                      title: '${w.word} (US) · ${w.cnDefinition}',
                      isUk: false,
                      wordKey: w.word,
                    ),
                  ),
                  _PhoneticPillButton(
                    tag: 'UK',
                    ipa: w.phoneticUk.isNotEmpty ? w.phoneticUk : '/英音/',
                    onTap: () => _speakText(
                      text: w.word,
                      title: '${w.word} (UK) · ${w.cnDefinition}',
                      isUk: true,
                      wordKey: w.word,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // 3. 中英双解
              Text(
                w.cnDefinition,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                w.enDefinition,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AzTheme.secondaryTextColor(context),
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 9),

              // 4. 趣味记忆钩子 / 词根拆解切换条
              Container(
                padding: const EdgeInsets.fromLTRB(11, 7.5, 11, 7.5),
                decoration: BoxDecoration(
                  color: AzTheme.elevatedSurfaceColor(context),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AzTheme.subtleBorderColor(context)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => _showRootsTab = false),
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: Text(
                              '趣味记忆法',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: !_showRootsTab
                                    ? accent
                                    : AzTheme.mutedTextColor(context),
                              ),
                            ),
                          ),
                        ),
                        if (w.memoryTips.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '|',
                              style: TextStyle(
                                fontSize: 11,
                                color: AzTheme.subtleBorderColor(context),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => setState(() => _showRootsTab = true),
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: Text(
                                '词根与同族词',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: _showRootsTab
                                      ? accent
                                      : AzTheme.mutedTextColor(context),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (_showRootsTab && w.memoryTips.isNotEmpty)
                          ? w.memoryTips
                          : w.funMnemonic,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: scheme.onSurface.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),

              // 5. 数据库真实例句跟读条
              examplesAsync.maybeWhen(
                data: (examples) {
                  if (examples.isEmpty) return const SizedBox.shrink();
                  final ex = examples.first;
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7.5,
                      ),
                      decoration: BoxDecoration(
                        color: AzTheme.brandSoft(
                          context,
                        ).withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ex.enSentence,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.8,
                                    fontWeight: FontWeight.w600,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ex.cnTranslation,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.8,
                                    color: AzTheme.secondaryTextColor(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          AzKeycapButton(
                            compact: true,
                            variant: AzButtonVariant.primary,
                            icon: Icons.volume_up_rounded,
                            label: '读例句',
                            onPressed: () => _speakText(
                              text: ex.enSentence,
                              title: '${w.word} 例句 · ${ex.enSentence}',
                              isUk: false,
                              wordKey: w.word,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PhoneticPillButton extends StatefulWidget {
  const _PhoneticPillButton({
    required this.tag,
    required this.ipa,
    required this.onTap,
  });

  final String tag;
  final String ipa;
  final VoidCallback onTap;

  @override
  State<_PhoneticPillButton> createState() => _PhoneticPillButtonState();
}

class _PhoneticPillButtonState extends State<_PhoneticPillButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final accent = AzTheme.brandAccent(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: _hovered
                ? AzTheme.brandSoft(context)
                : AzTheme.elevatedSurfaceColor(context),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _hovered
                  ? accent.withValues(alpha: 0.45)
                  : AzTheme.subtleBorderColor(context),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.volume_up_rounded, size: 13.5, color: accent),
              const SizedBox(width: 5),
              Text(
                widget.tag,
                style: AzTheme.monoMetricStyle(
                  context,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                widget.ipa,
                style: AzTheme.ipaTextStyle(context, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniIconKeycap extends StatelessWidget {
  const _MiniIconKeycap({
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
        borderRadius: BorderRadius.circular(7),
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: AzTheme.cardSurfaceColor(context),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: AzTheme.subtleBorderColor(context)),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 15,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
