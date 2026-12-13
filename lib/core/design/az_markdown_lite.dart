import 'package:material_ui/material_ui.dart';

import '../../app/theme/az_theme.dart';

/// 零外部依赖的编辑级轻量 Markdown 排版引擎
/// 支持 ## / ### 标题、有序与无序列表、> 引用块、| 对比表格 |、**加粗** 与 `行内代码`
class AzMarkdownView extends StatelessWidget {
  const AzMarkdownView({super.key, required this.markdown});

  final String markdown;

  @override
  Widget build(BuildContext context) {
    final lines = markdown.replaceAll('\r\n', '\n').split('\n');
    final blocks = <Widget>[];
    var i = 0;

    while (i < lines.length) {
      final line = lines[i].trim();
      if (line.isEmpty) {
        i++;
        continue;
      }

      // Markdown 表格块
      if (line.startsWith('|') && line.endsWith('|')) {
        final tableLines = <String>[];
        while (i < lines.length && lines[i].trim().startsWith('|')) {
          tableLines.add(lines[i].trim());
          i++;
        }
        blocks.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: _buildTable(context, tableLines),
          ),
        );
        continue;
      }

      // 二级 / 三级标题
      if (line.startsWith('### ')) {
        blocks.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 6),
            child: Text(
              line.substring(4).trim(),
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        );
        i++;
        continue;
      }
      if (line.startsWith('## ')) {
        blocks.add(
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 7),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 15,
                  decoration: BoxDecoration(
                    color: AzTheme.brandAccent(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    line.substring(3).trim(),
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        i++;
        continue;
      }

      // 引用块
      if (line.startsWith('>')) {
        final quoteLines = <String>[];
        while (i < lines.length && lines[i].trim().startsWith('>')) {
          quoteLines.add(lines[i].trim().substring(1).trim());
          i++;
        }
        blocks.add(
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.fromLTRB(13, 10, 14, 10),
            decoration: BoxDecoration(
              color: AzTheme.brandSoft(context).withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(9),
              border: Border(
                left: BorderSide(
                  color: AzTheme.brandAccent(context),
                  width: 3,
                ),
              ),
            ),
            child: _RichInlineText(
              text: quoteLines.join('\n'),
              baseColor: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        );
        continue;
      }

      // 无序列表
      if (line.startsWith('- ') || line.startsWith('* ')) {
        blocks.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3.5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 7.5, right: 9, left: 2),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AzTheme.brandAccent(context),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(
                  child: _RichInlineText(text: line.substring(2).trim()),
                ),
              ],
            ),
          ),
        );
        i++;
        continue;
      }

      // 有序列表
      final numMatch = RegExp(r'^(\d+)\.\s+(.*)$').firstMatch(line);
      if (numMatch != null) {
        blocks.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.only(top: 1, right: 8),
                  decoration: BoxDecoration(
                    color: AzTheme.elevatedSurfaceColor(context),
                    borderRadius: BorderRadius.circular(5.5),
                    border: Border.all(color: AzTheme.subtleBorderColor(context)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    numMatch.group(1)!,
                    style: AzTheme.monoMetricStyle(
                      context,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                Expanded(child: _RichInlineText(text: numMatch.group(2)!)),
              ],
            ),
          ),
        );
        i++;
        continue;
      }

      // 普通段落
      blocks.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: _RichInlineText(text: line),
        ),
      );
      i++;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: blocks,
    );
  }

  Widget _buildTable(BuildContext context, List<String> rawLines) {
    final rows = <List<String>>[];
    for (final raw in rawLines) {
      final cells = raw
          .split('|')
          .map((c) => c.trim())
          .where((c) => c.isNotEmpty)
          .toList();
      if (cells.isEmpty) continue;
      // 跳过分隔线 | :--- | :--- |
      if (cells.every((c) => RegExp(r'^:?-{2,}:?$').hasMatch(c))) continue;
      rows.add(cells);
    }
    if (rows.isEmpty) return const SizedBox.shrink();

    final colCount = rows.first.length;
    final border = AzTheme.subtleBorderColor(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Table(
        border: TableBorder.symmetric(inside: BorderSide(color: border)),
        children: [
          for (var r = 0; r < rows.length; r++)
            TableRow(
              decoration: BoxDecoration(
                color: r == 0
                    ? AzTheme.elevatedSurfaceColor(context)
                    : AzTheme.cardSurfaceColor(context),
              ),
              children: [
                for (var c = 0; c < colCount; c++)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 8.5,
                    ),
                    child: _RichInlineText(
                      text: c < rows[r].length ? rows[r][c] : '',
                      forceBold: r == 0,
                      fontSize: 12.5,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _RichInlineText extends StatelessWidget {
  const _RichInlineText({
    required this.text,
    this.baseColor,
    this.forceBold = false,
    this.fontSize = 13.5,
  });

  final String text;
  final Color? baseColor;
  final bool forceBold;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = baseColor ?? AzTheme.secondaryTextColor(context);
    final spans = <InlineSpan>[];

    final tokenRegex = RegExp(r'(\*\*[^*]+\*\*|`[^`]+`|\*[^*]+\*)');
    var cursor = 0;

    for (final match in tokenRegex.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      final token = match.group(0)!;
      if (token.startsWith('**') && token.endsWith('**')) {
        spans.add(
          TextSpan(
            text: token.substring(2, token.length - 2),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
        );
      } else if (token.startsWith('`') && token.endsWith('`')) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(horizontal: 5.5, vertical: 1),
              decoration: BoxDecoration(
                color: AzTheme.elevatedSurfaceColor(context),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: AzTheme.subtleBorderColor(context)),
              ),
              child: Text(
                token.substring(1, token.length - 1),
                style: AzTheme.monoMetricStyle(
                  context,
                  fontSize: fontSize - 1.2,
                  fontWeight: FontWeight.w600,
                  color: AzTheme.brandAccent(context),
                ),
              ),
            ),
          ),
        );
      } else if (token.startsWith('*') && token.endsWith('*')) {
        spans.add(
          TextSpan(
            text: token.substring(1, token.length - 1),
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: scheme.onSurface,
            ),
          ),
        );
      }
      cursor = match.end;
    }

    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontFamily: AzTheme.uiFontFamily,
          fontFamilyFallback: AzTheme.uiFontFallback,
          fontSize: fontSize,
          height: 1.6,
          fontWeight: forceBold ? FontWeight.w700 : FontWeight.w400,
          color: forceBold ? scheme.onSurface : color,
        ),
        children: spans,
      ),
    );
  }
}
