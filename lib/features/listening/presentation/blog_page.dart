import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/az_theme.dart';
import '../../../core/design/az_kit.dart';
import '../../../core/design/az_markdown_lite.dart';
import '../../../core/tts/az_tts_service.dart';
import '../../../data/db/content_db.dart';
import '../../../data/db/database_providers.dart';

/// 英语精读与方法论专栏阅读器（读取 blog_posts 表 + Markdown 精排 + 阅读打卡）
class BlogPage extends ConsumerStatefulWidget {
  const BlogPage({super.key});

  @override
  ConsumerState<BlogPage> createState() => _BlogPageState();
}

class _BlogPageState extends ConsumerState<BlogPage> {
  String? _selectedSlug;

  List<String> _parseTags(String raw) {
    try {
      return (jsonDecode(raw) as List<dynamic>).map((e) => '$e').toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _auditionEnglishQuotes(BlogPost post) async {
    // 提取文章中的英文斜体/代码例句供语音试听
    final matches = RegExp(r'[A-Za-z][A-Za-z0-9 ,.;:?!-]{12,}')
        .allMatches(post.contentMd)
        .map((m) => m.group(0)!.trim())
        .toList();
    final sample = matches.isNotEmpty
        ? matches.join('. ')
        : 'Consistent slow listening and active reading build fluent English intuition.';
    await ref
        .read(azTtsServiceProvider)
        .speak(
          text: sample,
          voice: 'en-US-JennyNeural',
          title: '${post.title} · 英文例句导读',
          moduleType: 'blog',
        );
  }

  @override
  Widget build(BuildContext context) {
    final postsAsync = ref.watch(allBlogPostsProvider);
    final progressMap =
        ref.watch(allProgressStatesMapProvider).asData?.value ?? const {};

    return postsAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(child: Text('专栏文章加载失败：$e')),
      data: (posts) {
        if (posts.isEmpty) return const Center(child: Text('暂无专栏文章'));
        final active = posts.firstWhere(
          (p) => p.slug == _selectedSlug,
          orElse: () => posts.first,
        );

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 780;
              final listPane = _buildPostList(
                context,
                posts,
                active,
                progressMap,
              );
              final readerPane = _buildReader(context, active, progressMap);

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 288, child: listPane),
                    const SizedBox(width: 14),
                    Expanded(child: readerPane),
                  ],
                );
              }
              return Column(
                children: [
                  SizedBox(height: 150, child: listPane),
                  const SizedBox(height: 12),
                  Expanded(child: readerPane),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildPostList(
    BuildContext context,
    List<BlogPost> posts,
    BlogPost active,
    Map<String, dynamic> progressMap,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AzTheme.brandAccent(context);

    return AzSurfaceCard(
      padding: const EdgeInsets.all(10),
      child: ListView.separated(
        itemCount: posts.length,
        separatorBuilder: (_, _) => const SizedBox(height: 6),
        itemBuilder: (ctx, i) {
          final p = posts[i];
          final isSel = p.slug == active.slug;
          final done = progressMap['blog:${p.slug}']?.isCompleted == true;

          return GestureDetector(
            onTap: () => setState(() => _selectedSlug = p.slug),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSel ? AzTheme.brandSoft(ctx) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: isSel
                      ? Border.all(color: accent.withValues(alpha: 0.35))
                      : Border.all(color: Colors.transparent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AzBadge(
                          label: p.category,
                          tone: isSel
                              ? AzBadgeTone.accent
                              : AzBadgeTone.neutral,
                        ),
                        const Spacer(),
                        if (done)
                          Icon(
                            Icons.check_circle_rounded,
                            size: 15,
                            color: accent,
                          ),
                        const SizedBox(width: 4),
                        Text(
                          '${p.readingMinutes} min',
                          style: AzTheme.monoMetricStyle(ctx, fontSize: 10.5),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      p.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.2,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReader(
    BuildContext context,
    BlogPost post,
    Map<String, dynamic> progressMap,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final state = progressMap['blog:${post.slug}'];
    final completed = state?.isCompleted == true;
    final bookmarked = state?.isBookmarked == true;
    final tags = _parseTags(post.tagsJson);

    return AzSurfaceCard(
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AzEyebrow(text: 'EDITORIAL JOURNAL', accentDot: true),
                const SizedBox(width: 8),
                AzBadge(label: post.difficulty, tone: AzBadgeTone.accent),
                const SizedBox(width: 6),
                AzBadge(
                  label: '${post.wordCount} 字 · 约 ${post.readingMinutes} 分钟',
                ),
                const Spacer(),
                AzKeycapButton(
                  compact: true,
                  variant: AzButtonVariant.secondary,
                  icon: Icons.volume_up_rounded,
                  label: '朗读文中例句',
                  onPressed: () => _auditionEnglishQuotes(post),
                ),
                const SizedBox(width: 8),
                AzKeycapButton(
                  compact: true,
                  variant: bookmarked
                      ? AzButtonVariant.primary
                      : AzButtonVariant.secondary,
                  icon: bookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  label: bookmarked ? '已收藏' : '收藏',
                  onPressed: () => ref
                      .read(userDbProvider)
                      .saveProgressState(
                        moduleType: 'blog',
                        targetId: post.slug,
                        isBookmarked: !bookmarked,
                      ),
                ),
                const SizedBox(width: 8),
                AzKeycapButton(
                  compact: true,
                  variant: completed
                      ? AzButtonVariant.accent
                      : AzButtonVariant.secondary,
                  icon: completed
                      ? Icons.check_circle_rounded
                      : Icons.check_circle_outline_rounded,
                  label: completed ? '已读完打卡' : '完成阅读',
                  onPressed: () async {
                    await ref
                        .read(userDbProvider)
                        .saveProgressState(
                          moduleType: 'blog',
                          targetId: post.slug,
                          isCompleted: !completed,
                          scrollProgress: !completed ? 1.0 : 0.0,
                        );
                    if (!completed) {
                      await ref
                          .read(userDbProvider)
                          .logLearningEvent(
                            moduleType: 'blog',
                            targetId: post.slug,
                            action: 'read_complete',
                            durationSec: post.readingMinutes * 60,
                          );
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              post.title,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: scheme.onSurface,
              ),
            ),
            if (post.subtitle.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                post.subtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: AzTheme.secondaryTextColor(context),
                ),
              ),
            ],
            if (tags.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: tags.map((t) => AzBadge(label: '# $t')).toList(),
              ),
            ],
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(height: 1),
            ),
            AzMarkdownView(markdown: post.contentMd),
          ],
        ),
      ),
    );
  }
}
