import 'dart:convert';
import 'dart:io';

/// 从开源词典 ECDICT (MIT License, https://github.com/skywind3000/ECDICT)
/// 按词频 + 四六级标记筛选核心 2000 词，生成离线本地词库 JSON 文件。
///
/// 用法：
///   `dart run tools/build_ecdict_lexicon.dart <path/to/ecdict.csv> [output.json]`
Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln(
      '用法: dart run tools/build_ecdict_lexicon.dart <ecdict.csv 路径> [输出路径]',
    );
    exitCode = 64;
    return;
  }

  final inputPath = args[0];
  final outputPath = args.length >= 2 ? args[1] : 'assets/lexicon/core_2000.json';
  const targetCount = 2000;
  const lexiconVersion = '2026.12.2';

  final inputFile = File(inputPath);
  if (!inputFile.existsSync()) {
    stderr.writeln('找不到 ECDICT CSV 文件: $inputPath');
    exitCode = 2;
    return;
  }

  stdout.writeln('正在读取 ECDICT 词典: $inputPath ...');

  final candidates = <_EcdictCandidate>[];
  final seenWords = <String>{};

  var lineNumber = 0;
  var wordIdx = 0;
  var phoneticIdx = 1;
  var translationIdx = 3;
  var posIdx = 4;
  var collinsIdx = 5;
  var oxfordIdx = 6;
  var tagIdx = 7;
  var bncIdx = 8;
  var frqIdx = 9;

  final lines = inputFile
      .openRead()
      .transform(utf8.decoder)
      .transform(const LineSplitter());

  await for (final rawLine in lines) {
    lineNumber++;
    if (rawLine.isEmpty) continue;

    final fields = _parseCsvLine(rawLine);
    if (lineNumber == 1) {
      final header = fields.map((e) => e.trim().toLowerCase()).toList();
      wordIdx = header.indexOf('word');
      phoneticIdx = header.indexOf('phonetic');
      translationIdx = header.indexOf('translation');
      posIdx = header.indexOf('pos');
      collinsIdx = header.indexOf('collins');
      oxfordIdx = header.indexOf('oxford');
      tagIdx = header.indexOf('tag');
      bncIdx = header.indexOf('bnc');
      frqIdx = header.indexOf('frq');
      if (wordIdx < 0 || phoneticIdx < 0 || translationIdx < 0 || tagIdx < 0) {
        stderr.writeln('CSV 表头格式不符合 ECDICT 规范: $header');
        exitCode = 1;
        return;
      }
      continue;
    }

    String fieldAt(int idx) =>
        (idx >= 0 && idx < fields.length) ? fields[idx].trim() : '';

    final word = fieldAt(wordIdx);
    // 严格筛选纯小写英文词条（2-20 字母），排除缩写、专有名词、短语与标点噪音
    if (!_validWordPattern.hasMatch(word)) continue;

    final lower = word.toLowerCase();
    if (seenWords.contains(lower)) continue;

    // 必须具备四级 (cet4) 或六级 (cet6) 标记
    final rawTags = fieldAt(tagIdx)
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toSet();
    final hasCet4 = rawTags.contains('cet4');
    final hasCet6 = rawTags.contains('cet6');
    if (!hasCet4 && !hasCet6) continue;

    final frq = int.tryParse(fieldAt(frqIdx)) ?? 0;
    final bnc = int.tryParse(fieldAt(bncIdx)) ?? 0;
    // 要求具有有效语料词频排名（优先使用现代语料 frq，其次 bnc）
    if (frq <= 0 && bnc <= 0) continue;

    final phonetic = _normalizePhonetic(fieldAt(phoneticIdx));
    if (phonetic.isEmpty) continue;

    final rawTranslation = fieldAt(translationIdx);
    final rawPos = fieldAt(posIdx);
    final cleanedMeaning = _cleanChineseMeaning(rawTranslation);
    if (cleanedMeaning.isEmpty) continue;

    final partOfSpeech = _extractPartOfSpeech(rawTranslation, rawPos);
    if (partOfSpeech.isEmpty) continue;

    final collins = int.tryParse(fieldAt(collinsIdx)) ?? 0;
    final oxford = int.tryParse(fieldAt(oxfordIdx)) ?? 0;
    final examTags = (hasCet4 && hasCet6)
        ? 'CET4/CET6'
        : (hasCet4 ? 'CET4' : 'CET6');

    // 综合词频排序分（越小越高频）：现代语料 frq 为主、BNC 为辅
    final double sortScore;
    if (frq > 0 && bnc > 0) {
      sortScore = frq * 0.65 + bnc * 0.35;
    } else if (frq > 0) {
      sortScore = frq.toDouble();
    } else {
      sortScore = bnc.toDouble() + 5000.0;
    }

    seenWords.add(lower);
    candidates.add(
      _EcdictCandidate(
        word: lower,
        phonetic: phonetic,
        partOfSpeech: partOfSpeech,
        meaningZh: cleanedMeaning,
        examTags: examTags,
        ecdictFrq: frq,
        ecdictBnc: bnc,
        collins: collins,
        oxford: oxford,
        sortScore: sortScore,
      ),
    );
  }

  stdout.writeln(
    'ECDICT 解析完成（共 $lineNumber 行），符合四六级 + 词频 + 音标/释义完整的候选词：${candidates.length} 个。',
  );

  if (candidates.length < targetCount) {
    stderr.writeln('候选词不足 $targetCount 个，无法生成核心词库！');
    exitCode = 1;
    return;
  }

  candidates.sort((a, b) {
    final cmpScore = a.sortScore.compareTo(b.sortScore);
    if (cmpScore != 0) return cmpScore;
    final cmpCollins = b.collins.compareTo(a.collins);
    if (cmpCollins != 0) return cmpCollins;
    final cmpOxford = b.oxford.compareTo(a.oxford);
    if (cmpOxford != 0) return cmpOxford;
    return a.word.compareTo(b.word);
  });

  final selected = candidates.take(targetCount).toList(growable: false);

  var cet4Only = 0;
  var cet6Only = 0;
  var cet4And6 = 0;
  final wordMaps = <Map<String, dynamic>>[];

  for (var i = 0; i < selected.length; i++) {
    final c = selected[i];
    if (c.examTags == 'CET4') cet4Only++;
    if (c.examTags == 'CET6') cet6Only++;
    if (c.examTags == 'CET4/CET6') cet4And6++;

    wordMaps.add({
      'word': c.word,
      'phonetic': c.phonetic,
      'part_of_speech': c.partOfSpeech,
      'meaning_zh': c.meaningZh,
      'frequency_rank': i + 1,
      'exam_tags': c.examTags,
      'example_en': '',
      'example_zh': '',
      'memory_tip': '',
    });
  }

  final payload = <String, dynamic>{
    'lexicon_version': lexiconVersion,
    'lexicon_name': 'AZ 核心 2000 词（ECDICT 词频 + 四六级）',
    'source': 'ECDICT (https://github.com/skywind3000/ECDICT)',
    'license': 'MIT',
    'word_count': wordMaps.length,
    'words': wordMaps,
  };

  final outFile = File(outputPath);
  outFile.parent.createSync(recursive: true);
  // 紧凑 JSON 减小随包体积，同时保持纯文本 UTF-8 易于审查与 diff
  final encoded = jsonEncode(payload);
  outFile.writeAsStringSync(encoded, flush: true);

  stdout.writeln('已生成核心词库：$outputPath');
  stdout.writeln(
    '词库版本：$lexiconVersion | 总词数：${wordMaps.length} | 文件大小：${outFile.lengthSync()} 字节 (${(outFile.lengthSync() / 1024).toStringAsFixed(1)} KB)',
  );
  stdout.writeln(
    '四六级分布：CET4=$cet4Only, CET4/CET6=$cet4And6, CET6=$cet6Only',
  );
}

final RegExp _validWordPattern = RegExp(r'^[a-z]{2,20}$');
final RegExp _cjkPattern = RegExp(r'[\u4e00-\u9fff]');
final RegExp _posLinePrefixPattern = RegExp(
  r'^(n|v|vt|vi|adj|adv|a|ad|prep|conj|pron|num|art|aux|int|interj|det|abbr|modal)\.\s*',
  caseSensitive: false,
);

String _normalizePhonetic(String raw) {
  var s = raw
      .trim()
      // 修正 ECDICT 常见的西里尔字母 ә (U+04D9) 为标准国际音标 ə (U+0259)
      .replaceAll('\u04d9', '\u0259')
      .replaceAll(':', 'ː')
      .replaceAll(RegExp(r'\s+'), ' ');
  if (s.isEmpty) return '';
  if (s.startsWith('/') && s.endsWith('/')) {
    s = s.substring(1, s.length - 1).trim();
  } else if (s.startsWith('[') && s.endsWith(']')) {
    s = s.substring(1, s.length - 1).trim();
  }
  if (s.isEmpty) return '';
  return '/$s/';
}

final RegExp _domainBracketLinePattern = RegExp(r'^\[[^\]]+\]\s*');
final RegExp _senseSeparatorPattern = RegExp(r'[,，、;；]+');

String _normalizeMeaningPosPrefix(String rawPos) {
  return switch (rawPos.toLowerCase()) {
    'n' => 'n.',
    'v' || 'vt' || 'vi' => 'v.',
    'adj' || 'a' => 'adj.',
    'adv' || 'ad' => 'adv.',
    'prep' => 'prep.',
    'conj' => 'conj.',
    'pron' => 'pron.',
    'num' => 'num.',
    'art' || 'det' => 'art.',
    'aux' || 'modal' => 'aux.',
    'int' || 'interj' => 'int.',
    _ => '${rawPos.toLowerCase()}.',
  };
}

String _senseDedupKey(String raw) {
  return raw
      .trim()
      .replaceAll(RegExp(r'\s+'), '')
      .replaceAll('（', '(')
      .replaceAll('）', ')');
}

String _cleanChineseMeaning(String rawTranslation) {
  if (rawTranslation.isEmpty) return '';
  final unescaped = rawTranslation
      .replaceAll(r'\r\n', '\n')
      .replaceAll(r'\n', '\n')
      .replaceAll('\r', '\n');

  final rawLines = unescaped
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .where(
        (line) =>
            !line.startsWith('[网络]') &&
            !line.startsWith('[人名]') &&
            !line.startsWith('[地名]') &&
            !line.startsWith('[缩写]') &&
            !line.contains('人名)') &&
            !line.contains('地名)'),
      )
      .toList();

  if (rawLines.isEmpty) return '';

  // 优先保留通用释义行，避免重复的学科标签行（如 [计] [医] [化]）干扰阅读
  final generalLines = rawLines
      .where((line) => !_domainBracketLinePattern.hasMatch(line))
      .toList();
  final chosenLines = generalLines.isNotEmpty ? generalLines : rawLines;

  // 按词性分组并对分段释义全局去重（同时合并 vt./vi. 为 v.，彻底消除同义重复项）
  final groupedSenses = <String, List<String>>{};
  final groupOrder = <String>[];
  final seenSenses = <String>{};

  for (final line in chosenLines) {
    final match = _posLinePrefixPattern.firstMatch(line);
    final posKey = match != null
        ? _normalizeMeaningPosPrefix(match.group(1)!)
        : '';
    final body = match != null ? line.substring(match.end).trim() : line;
    if (body.isEmpty) continue;

    final segments = body
        .split(_senseSeparatorPattern)
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty);

    for (final seg in segments) {
      final key = _senseDedupKey(seg);
      if (key.isEmpty || !seenSenses.add(key)) continue;
      if (!groupedSenses.containsKey(posKey)) {
        groupedSenses[posKey] = <String>[];
        groupOrder.add(posKey);
      }
      final list = groupedSenses[posKey]!;
      if (list.length < 6) {
        list.add(seg);
      }
    }
  }

  final renderedGroups = <String>[];
  for (final posKey in groupOrder.take(3)) {
    final senses = groupedSenses[posKey]!;
    if (senses.isEmpty) continue;
    final joined = senses.join('，');
    renderedGroups.add(posKey.isEmpty ? joined : '$posKey $joined');
  }

  final concise = renderedGroups.join('；');
  if (!_cjkPattern.hasMatch(concise)) return '';
  return concise;
}

String _extractPartOfSpeech(String rawTranslation, String rawPos) {
  final found = <String>[];

  void addNormalized(String rawTag) {
    final normalized = switch (rawTag.toLowerCase()) {
      'n' => 'n.',
      'v' || 'vt' || 'vi' => 'v.',
      'adj' || 'a' || 'j' => 'adj.',
      'adv' || 'ad' || 'r' => 'adv.',
      'prep' || 'i' => 'prep.',
      'conj' || 'c' => 'conj.',
      'pron' || 'p' => 'pron.',
      'num' || 'm' => 'num.',
      'art' || 'd' || 'det' => 'art.',
      'aux' || 'modal' => 'aux.',
      'int' || 'interj' || 'u' => 'int.',
      _ => '',
    };
    if (normalized.isNotEmpty && !found.contains(normalized)) {
      found.add(normalized);
    }
  }

  final unescaped = rawTranslation
      .replaceAll(r'\r\n', '\n')
      .replaceAll(r'\n', '\n');
  for (final rawLine in unescaped.split('\n')) {
    final line = rawLine.trim();
    final match = _posLinePrefixPattern.firstMatch(line);
    if (match != null) {
      addNormalized(match.group(1)!);
    }
  }

  if (found.isEmpty && rawPos.isNotEmpty) {
    for (final part in rawPos.split('/')) {
      final code = part.split(':').first.trim();
      if (code.isNotEmpty) {
        addNormalized(code);
      }
    }
  }

  return found.take(3).join(' / ');
}

/// 标准 RFC 4180 单行 CSV 解析（支持引号包裹与双引号转义 ""）
List<String> _parseCsvLine(String line) {
  final result = <String>[];
  final buffer = StringBuffer();
  var inQuotes = false;

  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (inQuotes) {
      if (ch == '"') {
        if (i + 1 < line.length && line[i + 1] == '"') {
          buffer.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        buffer.write(ch);
      }
    } else {
      if (ch == '"') {
        inQuotes = true;
      } else if (ch == ',') {
        result.add(buffer.toString());
        buffer.clear();
      } else {
        buffer.write(ch);
      }
    }
  }
  result.add(buffer.toString());
  return result;
}

class _EcdictCandidate {
  const _EcdictCandidate({
    required this.word,
    required this.phonetic,
    required this.partOfSpeech,
    required this.meaningZh,
    required this.examTags,
    required this.ecdictFrq,
    required this.ecdictBnc,
    required this.collins,
    required this.oxford,
    required this.sortScore,
  });

  final String word;
  final String phonetic;
  final String partOfSpeech;
  final String meaningZh;
  final String examTags;
  final int ecdictFrq;
  final int ecdictBnc;
  final int collins;
  final int oxford;
  final double sortScore;
}
