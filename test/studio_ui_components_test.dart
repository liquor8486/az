import 'package:az/app/theme/az_theme.dart';
import 'package:az/core/design/az_kit.dart';
import 'package:az/core/design/az_markdown_lite.dart';
import 'package:az/core/design/az_waveform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AZ Editorial Acoustic Studio design primitives', () {
    testWidgets('renders AzSurfaceCard, AzKeycapButton, AzSegmentedControl cleanly', (
      tester,
    ) async {
      var selectedSegment = 0;
      var buttonTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AzTheme.light(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => AzSurfaceCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AzEyebrow(text: 'STUDIO TEST', accentDot: true),
                    AzSegmentedControl<int>(
                      selected: selectedSegment,
                      segments: const [
                        (0, '慢速 0.70x', null),
                        (1, '原速 1.00x', null),
                      ],
                      onChanged: (v) => setState(() => selectedSegment = v),
                    ),
                    AzKeycapButton(
                      variant: AzButtonVariant.primary,
                      label: '立即试听',
                      onPressed: () => buttonTapped = true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('STUDIO TEST'), findsOneWidget);
      expect(find.text('慢速 0.70x'), findsOneWidget);
      expect(find.text('原速 1.00x'), findsOneWidget);

      await tester.tap(find.text('原速 1.00x'));
      await tester.pumpAndSettle();
      expect(selectedSegment, 1);

      await tester.tap(find.text('立即试听'));
      await tester.pump();
      expect(buttonTapped, isTrue);
    });

    testWidgets('renders AzMarkdownView headings, tables, quotes and code spans', (
      tester,
    ) async {
      const sampleMd = '''
## 时态对比速查
1. **一般现在时**：表示常态与习惯（`I study every day.`）
> 每天坚持 15 分钟缓慢听力。
| 维度 | 一般现在时 | 现在进行时 |
| :--- | :--- | :--- |
| 结构 | 原形 / `-s` | `am / is / are + V-ing` |
''';

      await tester.pumpWidget(
        MaterialApp(
          theme: AzTheme.dark(),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: AzMarkdownView(markdown: sampleMd),
            ),
          ),
        ),
      );

      expect(find.text('时态对比速查'), findsOneWidget);
      expect(find.text('I study every day.'), findsOneWidget);
      expect(find.findRichTextContaining('一般现在时'), findsWidgets);
    });

    testWidgets('renders AzAcousticWaveform and dispatches seek ratio', (
      tester,
    ) async {
      double? seekedRatio;

      await tester.pumpWidget(
        MaterialApp(
          theme: AzTheme.light(),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 200,
                height: 30,
                child: AzAcousticWaveform(
                  seedText: 'Stay hungry, stay foolish.',
                  isPlaying: false,
                  progress: 0.4,
                  onSeekRatio: (r) => seekedRatio = r,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AzAcousticWaveform));
      await tester.pump();
      expect(seekedRatio, isNotNull);
      expect(seekedRatio!, inInclusiveRange(0.0, 1.0));
    });
  });
}

extension _RichTextFinder on CommonFinders {
  Finder findRichTextContaining(String substring) {
    return byWidgetPredicate(
      (widget) =>
          widget is RichText && widget.text.toPlainText().contains(substring),
    );
  }
}
