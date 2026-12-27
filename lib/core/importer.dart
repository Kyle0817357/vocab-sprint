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
    final lower = filename.toLowerCase();
    if (lower.endsWith('.json')) {
      return parseJson(content, fallbackName: fallbackName ?? _stem(filename));
    }
    if (lower.endsWith('.csv') || lower.endsWith('.txt')) {
      return parseCsv(content, fallbackName: fallbackName ?? _stem(filename));
    }
    final trimmed = content.trimLeft();
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      return parseJson(content, fallbackName: fallbackName ?? _stem(filename));
    }
    return parseCsv(content, fallbackName: fallbackName ?? _stem(filename));
  }

  ImportedBank parseJson(String content, {String fallbackName = 'Imported bank'}) {
    final issues = <ImportIssue>[];
    late final Object? decoded;
    try {
      decoded = jsonDecode(content);
    } on FormatException catch (error) {
      return ImportedBank(
        name: fallbackName,
        words: const [],
        issues: [ImportIssue('Invalid JSON: ${error.message}')],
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
      );
    }

    final words = <VocabWord>[];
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
        order: words.length,
        row: i + 1,
        issues: issues,
      );
      if (parsed != null) {
        words.add(parsed);
      }
    }

    if (words.isEmpty) {
      issues.add(const ImportIssue('No valid words found'));
    }
    return ImportedBank(name: name, words: words, issues: issues);
  }

  ImportedBank parseCsv(String content, {String fallbackName = 'Imported bank'}) {
    final issues = <ImportIssue>[];
    final rows = csv.decode(content);
    if (rows.isEmpty) {
      return ImportedBank(
        name: fallbackName,
        words: const [],
        issues: const [ImportIssue('CSV is empty')],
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
    var start = 0;

    if (hasHeader) {
      start = 1;
      englishIdx = _indexOf(header, const ['english', 'word', 'en']);
      chineseIdx = _indexOf(header, const ['chinese', 'meaning', 'zh', 'cn']);
      phoneticIdx = _indexOf(header, const ['phonetic', 'ipa']);
      audioIdx = _indexOf(header, const ['audio']);
      tagIdx = _indexOf(header, const ['tag']);
      if (englishIdx < 0 || chineseIdx < 0) {
        return ImportedBank(
          name: fallbackName,
          words: const [],
          issues: const [
            ImportIssue('CSV header must include english and chinese columns'),
          ],
        );
      }
    }

    final words = <VocabWord>[];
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
        order: words.length,
        row: i + 1,
        issues: issues,
      );
      if (parsed != null) {
        words.add(parsed);
      }
    }

    if (words.isEmpty) {
      issues.add(const ImportIssue('No valid words found'));
    }
    return ImportedBank(name: fallbackName, words: words, issues: issues);
  }

  VocabWord? _wordFromFields({
    required String english,
    required String chinese,
    required String phonetic,
    required String audio,
    required String tag,
    required int order,
    required int row,
    required List<ImportIssue> issues,
  }) {
    if (english.isEmpty || chinese.isEmpty) {
      issues.add(
        ImportIssue('Each word needs english and chinese', row: row),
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
