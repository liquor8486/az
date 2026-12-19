import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// 核心词库校验脚本：
/// 1. 校验词条数 == 2000
/// 2. 校验无重复词（忽略大小写）
/// 3. 校验音标、中文释义、词性、词频排名、四六级标记均无空值
/// 4. 校验第 2 步要求留空的例句/记忆法字段均为 ""
/// 5. 支持 --sample=10 随机抽样打印全部字段
Future<void> main(List<String> args) async {
  var lexiconPath = 'assets/lexicon/core_2000.json';
  var sampleCount = 10;
  int? seed;

  for (final arg in args) {
    if (arg.startsWith('--path=')) {
      lexiconPath = arg.substring('--path='.length);
    } else if (arg.startsWith('--sample=')) {
      sampleCount = int.tryParse(arg.substring('--sample='.length)) ?? 10;
    } else if (arg.startsWith('--seed=')) {
      seed = int.tryParse(arg.substring('--seed='.length));
    }
  }

  final file = File(lexiconPath);
  if (!file.existsSync()) {
    stderr.writeln('FAIL: 找不到词库文件 $lexiconPath');
    exitCode = 2;
    return;
  }

  final raw = await file.readAsString();
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) {
    stderr.writeln('FAIL: 词库顶层必须是 JSON Object');
    exitCode = 1;
    return;
  }

  final version = (decoded['lexicon_version'] as String? ?? '').trim();
  final source = (decoded['source'] as String? ?? '').trim();
  final words = decoded['words'];
  if (words is! List) {
    stderr.writeln('FAIL: 缺少 words 数组');
    exitCode = 1;
    return;
  }

  final seen = <String>{};
  var duplicateCount = 0;
  var emptyWordCount = 0;
  var emptyPhoneticCount = 0;
  var emptyMeaningCount = 0;
  var emptyPosCount = 0;
  var emptyExamTagCount = 0;
  var invalidRankCount = 0;
  var nonEmptyReservedCount = 0;
  var duplicateSenseWordCount = 0;
  var cet4Count = 0;
  var cet6Count = 0;
  var cet46Count = 0;

  final posPrefix = RegExp(
    r'^(n|v|vt|vi|adj|adv|a|ad|prep|conj|pron|num|art|aux|int|interj|det|abbr|modal)\.\s*',
    caseSensitive: false,
  );
  final senseSep = RegExp(r'[,，、;；]+');

  for (final entry in words) {
    final map = entry as Map<String, dynamic>;
    final word = (map['word'] as String? ?? '').trim();
    final phonetic = (map['phonetic'] as String? ?? '').trim();
    final pos = (map['part_of_speech'] as String? ?? '').trim();
    final meaningZh = (map['meaning_zh'] as String? ?? '').trim();
    final rank = map['frequency_rank'];
    final examTags = (map['exam_tags'] as String? ?? '').trim();
    final exampleEn = (map['example_en'] as String? ?? '');
    final exampleZh = (map['example_zh'] as String? ?? '');
    final memoryTip = (map['memory_tip'] as String? ?? '');

    if (word.isEmpty) {
      emptyWordCount++;
    } else if (!seen.add(word.toLowerCase())) {
      duplicateCount++;
    }

    if (phonetic.isEmpty) emptyPhoneticCount++;
    if (meaningZh.isEmpty) emptyMeaningCount++;
    if (pos.isEmpty) emptyPosCount++;
    if (examTags.isEmpty) emptyExamTagCount++;
    if (rank is! int || rank <= 0) invalidRankCount++;
    if (exampleEn.isNotEmpty || exampleZh.isNotEmpty || memoryTip.isNotEmpty) {
      nonEmptyReservedCount++;
    }

    // 校验单条释义内无重复分段词义
    final senseSet = <String>{};
    var hasDupSense = false;
    for (final group in meaningZh.split('；')) {
      final body = group.trim().replaceFirst(posPrefix, '').trim();
      for (final seg in body.split(senseSep)) {
        final key = seg
            .trim()
            .replaceAll(RegExp(r'\s+'), '')
            .replaceAll('（', '(')
            .replaceAll('）', ')');
        if (key.isNotEmpty && !senseSet.add(key)) {
          hasDupSense = true;
        }
      }
    }
    if (hasDupSense) duplicateSenseWordCount++;

    if (examTags == 'CET4') cet4Count++;
    if (examTags == 'CET6') cet6Count++;
    if (examTags == 'CET4/CET6') cet46Count++;
  }

  final fileBytes = file.lengthSync();
  final passed =
      version.isNotEmpty &&
      words.length == 2000 &&
      duplicateCount == 0 &&
      emptyWordCount == 0 &&
      emptyPhoneticCount == 0 &&
      emptyMeaningCount == 0 &&
      emptyPosCount == 0 &&
      emptyExamTagCount == 0 &&
      invalidRankCount == 0 &&
      nonEmptyReservedCount == 0 &&
      duplicateSenseWordCount == 0;

  stdout.writeln('================ AZ 核心词库校验报告 ================');
  stdout.writeln('文件路径     : $lexiconPath');
  stdout.writeln(
    '文件体积     : $fileBytes 字节 (${(fileBytes / 1024).toStringAsFixed(2)} KB)',
  );
  stdout.writeln('词库版本     : $version');
  stdout.writeln('词典来源     : $source');
  stdout.writeln('词条总数     : ${words.length} (要求 == 2000)');
  stdout.writeln('重复词数     : $duplicateCount (要求 == 0)');
  stdout.writeln('空单词数     : $emptyWordCount (要求 == 0)');
  stdout.writeln('空音标数     : $emptyPhoneticCount (要求 == 0)');
  stdout.writeln('空中文释义数 : $emptyMeaningCount (要求 == 0)');
  stdout.writeln('空词性数     : $emptyPosCount (要求 == 0)');
  stdout.writeln('空四六级标记 : $emptyExamTagCount (要求 == 0)');
  stdout.writeln('无效词频排名 : $invalidRankCount (要求 == 0)');
  stdout.writeln('释义重复词条 : $duplicateSenseWordCount (要求 == 0)');
  stdout.writeln('例句/记忆法非空: $nonEmptyReservedCount (第 2 步要求 == 0)');
  stdout.writeln(
    '四六级分布   : CET4=$cet4Count | CET4/CET6=$cet46Count | CET6=$cet6Count',
  );
  stdout.writeln('校验结论     : ${passed ? "PASS (全部通过)" : "FAIL (存在异常)"}');
  stdout.writeln('====================================================');

  if (sampleCount > 0 && words.isNotEmpty) {
    final rng = seed != null ? Random(seed) : Random();
    final indices = List<int>.generate(words.length, (i) => i)..shuffle(rng);
    final chosen = indices.take(sampleCount).toList()..sort();
    stdout.writeln('\n--- 随机抽样 $sampleCount 词（全部字段）---');
    for (var n = 0; n < chosen.length; n++) {
      final w = words[chosen[n]] as Map<String, dynamic>;
      stdout.writeln(
        '${n + 1}. word=${w['word']} | phonetic=${w['phonetic']} | part_of_speech=${w['part_of_speech']} | meaning_zh=${w['meaning_zh']} | frequency_rank=${w['frequency_rank']} | exam_tags=${w['exam_tags']} | example_en="${w['example_en']}" | example_zh="${w['example_zh']}" | memory_tip="${w['memory_tip']}"',
      );
    }
  }

  if (!passed) {
    exitCode = 1;
  }
}
