import 'dart:convert';

import 'package:csv/csv.dart';

import '../data/models.dart';

class WordBankImporter {
  const WordBankImporter();

  ImportedBank parse({
    required String content,
    required String filename,
    String? fallbackName,
  }) {
    final stripped = stripBom(content);
    final lower = filename.toLowerCase();
    if (lower.endsWith('.json')) {
      return parseJson(stripped, fallbackName: fallbackName ?? _stem(filename));
    }
    if (lower.endsWith('.tsv')) {
      return parseDelimited(
        stripped,
        fallbackName: fallbackName ?? _stem(filename),
        delimiter: '\t',
        format: 'tsv',
        hadBom: stripped != content,
      );
    }
    if (lower.endsWith('.csv') || lower.endsWith('.txt')) {
      return parseDelimited(
        stripped,
        fallbackName: fallbackName ?? _stem(filename),
        delimiter: detectDelimiter(stripped),
        format: detectDelimiter(stripped) == '\t' ? 'tsv' : 'csv',
        hadBom: stripped != content,
      );
    }
    final trimmed = stripped.trimLeft();
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      return parseJson(stripped, fallbackName: fallbackName ?? _stem(filename));
    }
    final delimiter = detectDelimiter(stripped);
    return parseDelimited(
      stripped,
      fallbackName: fallbackName ?? _stem(filename),
      delimiter: delimiter,
      format: delimiter == '\t' ? 'tsv' : 'csv',
      hadBom: stripped != content,
    );
  }

  ImportedBank parseJson(String content, {String fallbackName = 'Imported bank'}) {
    final hadBom = content.startsWith('\uFEFF');
    final source = stripBom(content);
    final issues = <ImportIssue>[];
    late final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (error) {
      return ImportedBank(
        name: fallbackName,
        words: const [],
        issues: [ImportIssue('Invalid JSON: ${error.message}')],
        hadBom: hadBom,
        format: 'json',
      );
    }

    String name = fallbackName;
    List<dynamic> rawWords;
    if (decoded is Map<String, dynamic>) {
      name = (decoded['name'] as String?)?.trim().isNotEmpty == true
          ? decoded['name'] as String
          : fallbackName;
      final words = decoded['words'];
      if (words is! List) {
        return ImportedBank(
          name: name,
          words: const [],
          issues: const [ImportIssue('JSON object must contain a "words" array')],
          hadBom: hadBom,
          format: 'json',
        );
      }
      rawWords = words;
    } else if (decoded is List) {
      rawWords = decoded;
    } else {
      return ImportedBank(
        name: fallbackName,
        words: const [],
        issues: const [ImportIssue('JSON must be an object or an array of words')],
        hadBom: hadBom,
        format: 'json',
      );
    }

    final words = <VocabWord>[];
    final seen = <String>{};
    final duplicates = <String>[];
    for (var i = 0; i < rawWords.length; i++) {
      final row = rawWords[i];
      if (row is! Map) {
        issues.add(ImportIssue('Word entry must be an object', row: i + 1));
        continue;
      }
      final map = row.map((key, value) => MapEntry(key.toString(), value));
      final parsed = _wordFromFields(
        english: _string(map, const ['english', 'word', 'en']),
        chinese: _string(map, const ['chinese', 'meaning', 'zh', 'cn']),
        phonetic: _string(map, const ['phonetic', 'ipa']),
        audio: _string(map, const ['audio']),
        tag: _string(map, const ['tag']),
        unit: _int(map, const ['unit']),
        group: _int(map, const ['group']),
        order: words.length,
        row: i + 1,
        issues: issues,
      );
      if (parsed == null) continue;
      final key = parsed.english.toLowerCase();
      if (!seen.add(key)) {
        duplicates.add(parsed.english);
        continue;
      }
      words.add(parsed);
    }

    if (words.isEmpty) {
      issues.add(const ImportIssue('No valid words found'));
    }
    return ImportedBank(
      name: name,
      words: words,
      issues: issues,
      duplicateWords: duplicates,
      hadBom: hadBom,
      format: 'json',
    );
  }

  ImportedBank parseCsv(String content, {String fallbackName = 'Imported bank'}) {
    final hadBom = content.startsWith('\uFEFF');
    final source = stripBom(content);
    return parseDelimited(
      source,
      fallbackName: fallbackName,
      delimiter: detectDelimiter(source),
      format: detectDelimiter(source) == '\t' ? 'tsv' : 'csv',
      hadBom: hadBom,
    );
  }

  ImportedBank parseDelimited(
    String content, {
    String fallbackName = 'Imported bank',
    required String delimiter,
    String format = 'csv',
    bool hadBom = false,
  }) {
    final issues = <ImportIssue>[];
    final decoder = CsvDecoder(
      fieldDelimiter: delimiter,
      dynamicTyping: false,
    );
    late final List<List<dynamic>> rows;
    try {
      rows = decoder.convert(content);
    } catch (error) {
      return ImportedBank(
        name: fallbackName,
        words: const [],
        issues: [ImportIssue('Unable to parse delimited text: $error')],
        hadBom: hadBom,
        delimiter: delimiter,
        format: format,
      );
    }
    if (rows.isEmpty) {
      return ImportedBank(
        name: fallbackName,
        words: const [],
        issues: const [ImportIssue('CSV is empty')],
        hadBom: hadBom,
        delimiter: delimiter,
        format: format,
      );
    }

    final header = [
      for (final cell in rows.first) cell.toString().trim().toLowerCase(),
    ];
    final hasHeader = header.contains('english') ||
        header.contains('word') ||
        header.contains('chinese') ||
        header.contains('meaning');

    var englishIdx = 0;
    var chineseIdx = 1;
    var phoneticIdx = 2;
    var audioIdx = 3;
    var tagIdx = 4;
    var unitIdx = -1;
    var groupIdx = -1;
    var start = 0;

    if (hasHeader) {
      start = 1;
      englishIdx = _indexOf(header, const ['english', 'word', 'en']);
      chineseIdx = _indexOf(header, const ['chinese', 'meaning', 'zh', 'cn']);
      phoneticIdx = _indexOf(header, const ['phonetic', 'ipa']);
      audioIdx = _indexOf(header, const ['audio']);
      tagIdx = _indexOf(header, const ['tag']);
      unitIdx = _indexOf(header, const ['unit']);
      groupIdx = _indexOf(header, const ['group']);
      if (englishIdx < 0 || chineseIdx < 0) {
        return ImportedBank(
          name: fallbackName,
          words: const [],
          issues: const [
            ImportIssue('CSV header must include english/word and chinese/meaning columns'),
          ],
          hadBom: hadBom,
          delimiter: delimiter,
          format: format,
        );
      }
    }

    final words = <VocabWord>[];
    final seen = <String>{};
    final duplicates = <String>[];
    for (var i = start; i < rows.length; i++) {
      final row = rows[i];
      if (row.every((cell) => cell.toString().trim().isEmpty)) {
        continue;
      }
      String cell(int index) {
        if (index < 0 || index >= row.length) return '';
        return row[index].toString().trim();
      }

      final parsed = _wordFromFields(
        english: cell(englishIdx),
        chinese: cell(chineseIdx),
        phonetic: cell(phoneticIdx),
        audio: cell(audioIdx),
        tag: cell(tagIdx),
        unit: int.tryParse(cell(unitIdx)),
        group: int.tryParse(cell(groupIdx)),
        order: words.length,
        row: i + 1,
        issues: issues,
      );
      if (parsed == null) continue;
      final key = parsed.english.toLowerCase();
      if (!seen.add(key)) {
        duplicates.add(parsed.english);
        continue;
      }
      words.add(parsed);
    }

    if (words.isEmpty) {
      issues.add(const ImportIssue('No valid words found'));
    }
    return ImportedBank(
      name: fallbackName,
      words: words,
      issues: issues,
      duplicateWords: duplicates,
      hadBom: hadBom,
      delimiter: delimiter,
      format: format,
    );
  }

  String stripBom(String content) {
    if (content.startsWith('\uFEFF')) {
      return content.substring(1);
    }
    return content;
  }

  String detectDelimiter(String content) {
    final firstLine = stripBom(content).split(RegExp(r'\r?\n')).first;
    final tabs = '\t'.allMatches(firstLine).length;
    final commas = ','.allMatches(firstLine).length;
    if (tabs > commas) return '\t';
    return ',';
  }

  VocabWord? _wordFromFields({
    required String english,
    required String chinese,
    required String phonetic,
    required String audio,
    required String tag,
    required int? unit,
    required int? group,
    required int order,
    required int row,
    required List<ImportIssue> issues,
  }) {
    if (english.isEmpty || chinese.isEmpty) {
      issues.add(
        ImportIssue('Each word needs english/word and chinese/meaning', row: row),
      );
      return null;
    }
    return VocabWord(
      id: 'import-$order-${english.toLowerCase()}',
      english: english,
      chinese: chinese,
      phonetic: phonetic.isEmpty ? null : phonetic,
      audio: audio.isEmpty ? null : audio,
      tag: tag.isEmpty ? null : tag,
      order: order,
      unit: unit,
      group: group,
    );
  }

  String _string(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return '';
  }

  int? _int(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value != null) {
        final parsed = int.tryParse(value.toString().trim());
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  int _indexOf(List<String> header, List<String> aliases) {
    for (final alias in aliases) {
      final index = header.indexOf(alias);
      if (index >= 0) return index;
    }
    return -1;
  }

  String _stem(String filename) {
    final name = filename.split(RegExp(r'[\\/]')).last;
    final dot = name.lastIndexOf('.');
    return dot <= 0 ? name : name.substring(0, dot);
  }
}
