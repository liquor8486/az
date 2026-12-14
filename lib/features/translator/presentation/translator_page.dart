import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/ai/deepseek_service.dart';
import '../../../core/config/env_config.dart';
import '../../../core/design/az_kit.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/database_providers.dart';
import '../../../data/db/user_db.dart';

final _recentSentencesStreamProvider = StreamProvider<List<Sentence>>((ref) {
  return ref.watch(userDbProvider).watchRecentSentences(limit: 30);
});

/// DeepSeek 双语精译、句型剖析与 AI 英语口语陪练工作台
class TranslatorPage extends ConsumerStatefulWidget {
  const TranslatorPage({super.key});

  @override
  ConsumerState<TranslatorPage> createState() => _TranslatorPageState();
}

class _TranslatorPageState extends ConsumerState<TranslatorPage> {
  static const List<TranslationResult> _curatedSamples = [
    TranslationResult(
      sourceText: '微小的日常精听习惯，终会锻造出从容自信的英语语感。',
      translatedText:
          'Small daily slow-listening habits eventually forge calm and confident English intuition.',
      sourceLang: 'zh',
      targetLang: 'en',
      grammarNotes: '主谓宾核心骨架：habits (S) + forge (V) + intuition (O)，动词 forge 比 build 更具“锤炼锻造”质感。',
      keyVocabulary: [
        'forge - v. 锻造，锤炼出',
        'intuition - n. 语感，直觉',
      ],
    ),
    TranslationResult(
      sourceText:
          'If you slow down the audio to 0.7x, every weak form and linking syllable becomes unmistakably clear.',
      translatedText: '如果你把音频放慢到 0.7 倍速，每一个弱读和连读音节都会变得格外清晰。',
      sourceLang: 'en',
      targetLang: 'zh',
      grammarNotes: 'If 引导真实条件状语从句，主句采用系表结构 becomes + unmistakably clear（毫不含糊地清晰）。',
      keyVocabulary: [
        'weak form - 弱读形式',
        'unmistakably - adv. 毫无疑问地，清晰无误地',
      ],
    ),
  ];

  int _mode = 0; // 0: 精译拆解, 1: AI 口语陪练
  final _inputCtrl = TextEditingController(
    text: _curatedSamples.first.sourceText,
  );
  final _chatCtrl = TextEditingController();
  bool _busy = false;
  String? _errorMsg;
  TranslationResult _currentResult = _curatedSamples.first;

  final List<DeepSeekMessage> _chatHistory = [
    const DeepSeekMessage(
      role: 'assistant',
      content:
          'Hello! I am your AZ English Studio coach. Tell me what topic you would like to practice today — daily conversation, job interviews, or speech shadowing!',
    ),
  ];

  @override
  void dispose() {
    _inputCtrl.dispose();
    _chatCtrl.dispose();
    super.dispose();
  }

  Future<void> _runTranslate() async {
    final raw = _inputCtrl.text.trim();
    if (raw.isEmpty) return;
    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    try {
      final res = await ref
          .read(deepSeekServiceProvider)
          .translateSentence(raw);
      setState(() => _currentResult = res);
      await ref
          .read(userDbProvider)
          .saveSentence(
            sourceText: res.sourceText,
            targetText: res.translatedText,
            sourceLang: res.sourceLang,
            targetLang: res.targetLang,
            grammarNotes: res.grammarNotes,
          );
      await ref
          .read(userDbProvider)
          .logLearningEvent(
            moduleType: 'translator',
            targetId: 'sentence',
            action: 'translate',
            durationSec: 25,
          );
    } catch (e) {
      setState(() => _errorMsg = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendChat() async {
    final text = _chatCtrl.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _errorMsg = null;
      _chatHistory.add(DeepSeekMessage(role: 'user', content: text));
      _chatCtrl.clear();
    });
    try {
      final reply = await ref
          .read(deepSeekServiceProvider)
          .chat(
            messages: _chatHistory,
            systemPrompt:
                '你是 AZ Studio 英语口语陪练导师。请先用地道自然的英文回应用户并推进对话，随后换行用一句简练中文给出表达润色或鼓励。',
          );
      if (mounted) {
        setState(() {
          _chatHistory.add(DeepSeekMessage(role: 'assistant', content: reply));
        });
      }
    } catch (e) {
      if (mounted) setState(() => _errorMsg = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _speakEnglish(String text) async {
    await ref
        .read(azTtsServiceProvider)
        .speak(
          text: text,
          voice: 'en-US-JennyNeural',
          title: text,
          moduleType: 'translator',
        );
  }

  Future<void> _bookmarkCurrent() async {
    await ref
        .read(userDbProvider)
        .saveSentence(
          sourceText: _currentResult.sourceText,
          targetText: _currentResult.translatedText,
          sourceLang: _currentResult.sourceLang,
          targetLang: _currentResult.targetLang,
          grammarNotes: _currentResult.grammarNotes,
          isFavorite: true,
        );
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('已收藏至跨端句子本')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasKey =
        ref.watch(envConfigProvider).asData?.value.hasDeepSeekApiKey ?? false;
    final historyAsync = ref.watch(_recentSentencesStreamProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AzSegmentedControl<int>(
                selected: _mode,
                segments: const [
                  (0, '双语精译与句型拆解', Icons.translate_rounded),
                  (1, 'AI 英语对话陪练', Icons.forum_outlined),
                ],
                onChanged: (m) => setState(() => _mode = m),
              ),
              const Spacer(),
              AzBadge(
                label: hasKey ? 'DeepSeek 实时引擎在线' : '本机未配 Key · 示例与朗读可用',
                tone: hasKey ? AzBadgeTone.accent : AzBadgeTone.amber,
              ),
              if (!hasKey) ...[
                const SizedBox(width: 8),
                AzKeycapButton(
                  compact: true,
                  variant: AzButtonVariant.secondary,
                  icon: Icons.key_rounded,
                  label: '配置 Key',
                  onPressed: () => context.go('/settings?section=ai'),
                ),
              ],
            ],
          ),
          if (_errorMsg != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AzTheme.warmAmber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: AzTheme.warmAmber.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                _errorMsg!,
                style: const TextStyle(fontSize: 12.2),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Expanded(
            child: _mode == 0
                ? _buildTranslationWorkspace(context, historyAsync)
                : _buildChatWorkspace(context),
          ),
        ],
      ),
    );
  }

  Widget _buildTranslationWorkspace(
    BuildContext context,
    AsyncValue<List<Sentence>> historyAsync,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final englishSide = _currentResult.targetLang == 'en'
        ? _currentResult.translatedText
        : _currentResult.sourceText;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;
        final mainPane = AzSurfaceCard(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AzEyebrow(text: 'SOURCE INPUT · 待译文本', accentDot: true),
                    const Spacer(),
                    for (var i = 0; i < _curatedSamples.length; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      AzKeycapButton(
                        compact: true,
                        variant: AzButtonVariant.ghost,
                        label: '示例 ${i + 1}',
                        onPressed: () => setState(() {
                          _currentResult = _curatedSamples[i];
                          _inputCtrl.text = _curatedSamples[i].sourceText;
                          _errorMsg = null;
                        }),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _inputCtrl,
                  maxLines: 3,
                  minLines: 2,
                  style: const TextStyle(fontSize: 13.8, height: 1.5),
                  decoration: const InputDecoration(
                    hintText: '输入中文或英文句子，自动完成地道互译与语法骨架拆解...',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    AzKeycapButton(
                      variant: AzButtonVariant.primary,
                      icon: Icons.auto_awesome_rounded,
                      label: 'DeepSeek 精译拆解',
                      loading: _busy,
                      onPressed: _runTranslate,
                    ),
                    const SizedBox(width: 8),
                    AzKeycapButton(
                      variant: AzButtonVariant.secondary,
                      icon: Icons.volume_up_rounded,
                      label: '朗读英文句',
                      onPressed: () => _speakEnglish(englishSide),
                    ),
                    const SizedBox(width: 8),
                    AzKeycapButton(
                      variant: AzButtonVariant.secondary,
                      icon: Icons.bookmark_add_outlined,
                      label: '收藏句子',
                      onPressed: _bookmarkCurrent,
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(height: 1),
                ),
                const AzEyebrow(text: 'TRANSLATION & SYNTAX BREAKDOWN'),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AzTheme.elevatedSurfaceColor(context),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: AzTheme.subtleBorderColor(context),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentResult.translatedText,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          height: 1.45,
                          color: scheme.onSurface,
                        ),
                      ),
                      if (_currentResult.grammarNotes.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          '句法剖析：${_currentResult.grammarNotes}',
                          style: TextStyle(
                            fontSize: 12.8,
                            height: 1.5,
                            color: AzTheme.secondaryTextColor(context),
                          ),
                        ),
                      ],
                      if (_currentResult.keyVocabulary.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _currentResult.keyVocabulary
                              .map(
                                (kv) => AzBadge(
                                  label: kv,
                                  tone: AzBadgeTone.accent,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );

        final sideHistory = AzSurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AzEyebrow(text: 'SAVED NOTEBOOK · 句子历史与收藏'),
              const SizedBox(height: 10),
              Expanded(
                child: historyAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text('$e'),
                  data: (rows) => rows.isEmpty
                      ? Center(
                          child: Text(
                            '点击左侧「收藏句子」即可将精译结果写入跨端数据库',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: AzTheme.mutedTextColor(context),
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: rows.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (ctx, i) {
                            final s = rows[i];
                            return Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AzTheme.elevatedSurfaceColor(ctx),
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: AzTheme.subtleBorderColor(ctx),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.sourceText,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    s.targetText,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AzTheme.mutedTextColor(ctx),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        );

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 64, child: mainPane),
              const SizedBox(width: 14),
              Expanded(flex: 36, child: sideHistory),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: mainPane),
            const SizedBox(height: 12),
            SizedBox(height: 180, child: sideHistory),
          ],
        );
      },
    );
  }

  Widget _buildChatWorkspace(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AzSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Expanded(
            child: ListView.separated(
              itemCount: _chatHistory.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) {
                final msg = _chatHistory[i];
                final isUser = msg.role == 'user';
                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: isUser
                            ? AzTheme.brandSoft(ctx)
                            : AzTheme.elevatedSurfaceColor(ctx),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isUser
                              ? AzTheme.brandAccent(ctx).withValues(alpha: 0.3)
                              : AzTheme.subtleBorderColor(ctx),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Flexible(
                            child: Text(
                              msg.content,
                              style: TextStyle(
                                fontSize: 13.2,
                                height: 1.5,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          if (!isUser) ...[
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () => _speakEnglish(
                                msg.content.split('\n').first,
                              ),
                              child: Icon(
                                Icons.volume_up_rounded,
                                size: 16,
                                color: AzTheme.brandAccent(ctx),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatCtrl,
                  onSubmitted: (_) => _sendChat(),
                  decoration: const InputDecoration(
                    hintText: '用英文（或中英混排）与 AI 导师自由对话练习...',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              AzKeycapButton(
                variant: AzButtonVariant.primary,
                icon: Icons.send_rounded,
                label: '发送',
                loading: _busy,
                onPressed: _sendChat,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
