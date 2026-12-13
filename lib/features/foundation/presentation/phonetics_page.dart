import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/audio/az_audio_controller.dart';
import '../../../core/design/az_kit.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/content_db.dart';
import '../../../data/db/database_providers.dart';

/// 26 英文字母 + 48 国际音标互动声学工作坊
class PhoneticsPage extends ConsumerStatefulWidget {
  const PhoneticsPage({super.key});

  @override
  ConsumerState<PhoneticsPage> createState() => _PhoneticsPageState();
}

class _PhoneticsPageState extends ConsumerState<PhoneticsPage> {
  String _categoryFilter = 'all';
  String _query = '';
  int _selectedId = -1;
  bool _useUkVoice = false;

  List<Map<String, String>> _parseExamples(String rawJson) {
    try {
      final list = jsonDecode(rawJson) as List<dynamic>;
      return list.map((e) {
        final m = e as Map<String, dynamic>;
        return {
          'word': (m['word'] ?? '').toString(),
          'ipa': (m['ipa'] ?? '').toString(),
          'cn': (m['cn'] ?? '').toString(),
        };
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _speakPhoneticItem(
    PhoneticItem item, {
    bool forceSlow = false,
  }) async {
    final examples = _parseExamples(item.examplesJson);
    // 针对纯 IPA 音标符号（如 /θ/），朗读其代表词组以避免引擎读出斜杠标点
    final spokenText = item.category == 'letter'
        ? item.symbol.split(' ').first
        : (examples.isNotEmpty
              ? examples.map((e) => e['word']!).join(', ')
              : item.symbol.replaceAll('/', ''));

    if (forceSlow && !ref.read(azAudioProvider).isSlowMode) {
      await ref.read(azAudioProvider.notifier).toggleSlowMode();
    }
    await ref
        .read(azTtsServiceProvider)
        .speak(
          text: spokenText,
          voice: _useUkVoice ? 'en-GB-SoniaNeural' : 'en-US-JennyNeural',
          title: '${item.symbol} (${item.name}) · $spokenText',
          moduleType: 'phonetics',
        );
    await ref
        .read(userDbProvider)
        .logLearningEvent(
          moduleType: 'phonetics',
          targetId: item.symbol,
          action: 'practice',
          durationSec: 12,
        );
  }

  Future<void> _speakWord(String word, String ipa, String cn) async {
    await ref
        .read(azTtsServiceProvider)
        .speak(
          text: word,
          voice: _useUkVoice ? 'en-GB-SoniaNeural' : 'en-US-JennyNeural',
          title: '$word $ipa · $cn',
          moduleType: 'phonetics_word',
        );
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(allPhoneticsProvider);

    return itemsAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('音标库加载失败：$e')),
      data: (allItems) {
        final filtered = allItems.where((it) {
          final matchCat =
              _categoryFilter == 'all' || it.category == _categoryFilter;
          if (!matchCat) return false;
          if (_query.trim().isEmpty) return true;
          final q = _query.trim().toLowerCase();
          return it.symbol.toLowerCase().contains(q) ||
              it.name.toLowerCase().contains(q) ||
              it.examplesJson.toLowerCase().contains(q);
        }).toList();

        final selected = filtered.isNotEmpty
            ? filtered.firstWhere(
                (it) => it.id == _selectedId,
                orElse: () => filtered.first,
              )
            : (allItems.isNotEmpty ? allItems.first : null);

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 顶部分类筛选与口音工具栏
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AzSegmentedControl<String>(
                    selected: _categoryFilter,
                    segments: const [
                      ('all', '全部 74', null),
                      ('vowel', '元音 20', null),
                      ('consonant', '辅音 28', null),
                      ('letter', '字母 26', null),
                    ],
                    onChanged: (v) => setState(() => _categoryFilter = v),
                  ),
                  SizedBox(
                    width: 210,
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      style: const TextStyle(fontSize: 12.5),
                      decoration: const InputDecoration(
                        hintText: '搜索音标、分类或例词...',
                        prefixIcon: Icon(Icons.search_rounded, size: 16),
                      ),
                    ),
                  ),
                  AzSegmentedControl<bool>(
                    selected: _useUkVoice,
                    segments: const [
                      (false, 'US 美音', null),
                      (true, 'UK 英音', null),
                    ],
                    onChanged: (v) => setState(() => _useUkVoice = v),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 主体分栏：左音素矩阵 + 右口型要领检视器
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 780;
                    final grid = _buildGrid(context, filtered, selected);
                    final inspector = selected != null
                        ? _buildInspector(context, selected)
                        : const SizedBox.shrink();

                    if (isWide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: grid),
                          const SizedBox(width: 14),
                          SizedBox(width: 320, child: inspector),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        Expanded(child: grid),
                        const SizedBox(height: 12),
                        SizedBox(height: 230, child: inspector),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGrid(
    BuildContext context,
    List<PhoneticItem> items,
    PhoneticItem? selected,
  ) {
    if (items.isEmpty) {
      return const AzSurfaceCard(
        child: Center(child: Text('未找到匹配的音标或字母')),
      );
    }
    final scheme = Theme.of(context).colorScheme;

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 128,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.18,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final it = items[i];
        final isSel = selected?.id == it.id;
        final examples = _parseExamples(it.examplesJson);
        final sampleWord = examples.isNotEmpty ? examples.first['word']! : '';

        return AzSurfaceCard(
          selected: isSel,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          onTap: () {
            setState(() => _selectedId = it.id);
            _speakPhoneticItem(it);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      it.name.split('·').first.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AzTheme.mutedTextColor(context),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.volume_up_rounded,
                    size: 13,
                    color: isSel
                        ? AzTheme.brandAccent(context)
                        : AzTheme.mutedTextColor(context),
                  ),
                ],
              ),
              Center(
                child: Text(
                  it.symbol,
                  style: AzTheme.ipaTextStyle(
                    context,
                    fontSize: 21,
                    color: isSel
                        ? AzTheme.brandAccent(context)
                        : scheme.onSurface,
                  ),
                ),
              ),
              Text(
                sampleWord,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AzTheme.monoMetricStyle(context, fontSize: 11),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInspector(BuildContext context, PhoneticItem item) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);
    final examples = _parseExamples(item.examplesJson);

    return AzSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AzEyebrow(text: 'ARTICULATION GUIDE', accentDot: true),
                const Spacer(),
                AzBadge(
                  label: item.ipaGuide.isNotEmpty ? item.ipaGuide : item.name,
                  tone: AzBadgeTone.accent,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item.symbol,
                  style: AzTheme.ipaTextStyle(
                    context,
                    fontSize: 40,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    item.name,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AzKeycapButton(
                    variant: AzButtonVariant.primary,
                    icon: Icons.volume_up_rounded,
                    label: _useUkVoice ? '英音示范' : '美音示范',
                    onPressed: () => _speakPhoneticItem(item),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AzKeycapButton(
                    variant: AzButtonVariant.secondary,
                    icon: Icons.hearing_rounded,
                    label: '慢速听口型',
                    onPressed: () => _speakPhoneticItem(item, forceSlow: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '发音口型与舌位要领',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AzTheme.elevatedSurfaceColor(context),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AzTheme.subtleBorderColor(context)),
              ),
              child: Text(
                item.articulationTip,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.55,
                  color: AzTheme.secondaryTextColor(context),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '高频代表例词（点击跟读）',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            for (final ex in examples) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AzSurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  color: AzTheme.elevatedSurfaceColor(context),
                  onTap: () => _speakWord(ex['word']!, ex['ipa']!, ex['cn']!),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  ex['word']!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  ex['ipa']!,
                                  style: AzTheme.ipaTextStyle(
                                    context,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              ex['cn']!,
                              style: TextStyle(
                                fontSize: 12,
                                color: AzTheme.mutedTextColor(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.play_circle_fill_rounded, color: accent, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
