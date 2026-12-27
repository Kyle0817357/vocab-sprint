import 'package:flutter_test/flutter_test.dart';
import 'package:vocab_sprint/core/csv_template.dart';
import 'package:vocab_sprint/core/importer.dart';

void main() {
  const importer = WordBankImporter();

  test('parses a JSON object bank with optional fields', () {
    const source = '''
    {
      "name": "Demo",
      "words": [
        {"english": "apple", "chinese": "苹果", "phonetic": "/ˈæpl/", "tag": "food"},
        {"english": "river", "chinese": "河流"}
      ]
    }
    ''';
    final bank = importer.parseJson(source);
    expect(bank.name, 'Demo');
    expect(bank.words, hasLength(2));
    expect(bank.words.first.english, 'apple');
    expect(bank.words.first.phonetic, '/ˈæpl/');
    expect(bank.words.last.chinese, '河流');
  });

  test('parses a JSON array bank', () {
    const source = '''
    [
      {"word": "window", "meaning": "窗户", "ipa": "/ˈwɪndoʊ/"}
    ]
    ''';
    final bank = importer.parseJson(source, fallbackName: 'Array bank');
    expect(bank.name, 'Array bank');
    expect(bank.words.single.english, 'window');
    expect(bank.words.single.chinese, '窗户');
  });

  test('parses CSV with a header and quoted commas', () {
    const source = '''
english,chinese,phonetic,audio,tag
apple,苹果,/ˈæpl/,,food
"ice cream","冰淇淋",,,food
broken,,
''';
    final bank = importer.parseCsv(source, fallbackName: 'csv-bank');
    expect(bank.words, hasLength(2));
    expect(bank.words.last.english, 'ice cream');
    expect(bank.issues, isNotEmpty);
  });

  test('rejects rows missing english or chinese', () {
    final bank = importer.parseCsv('english,chinese\n,\nhello,你好\n');
    expect(bank.words, hasLength(1));
    expect(bank.words.single.english, 'hello');
  });

  test('strips UTF-8 BOM and reads the new template headers', () {
    const source = '\uFEFFword,phonetic,meaning,unit,group\n'
        'apple,/ˈæpl/,苹果,1,1\n'
        'river,/ˈrɪvər/,河流,1,1\n';
    final bank = importer.parse(content: source, filename: 'bank.csv');
    expect(bank.hadBom, isTrue);
    expect(bank.words, hasLength(2));
    expect(bank.words.first.english, 'apple');
    expect(bank.words.first.chinese, '苹果');
    expect(bank.words.first.unit, 1);
    expect(bank.words.first.group, 1);
    expect(bank.previewRows, hasLength(2));
  });

  test('detects TSV delimiter and skips duplicate words', () {
    const source = 'word\tphonetic\tmeaning\tunit\tgroup\n'
        'apple\t/ˈæpl/\t苹果\t1\t1\n'
        'Apple\t/ˈæpl/\t苹果\t1\t1\n'
        'river\t/ˈrɪvər/\t河流\t1\t1\n'
        'broken\t\t\t1\t2\n';
    final bank = importer.parse(content: source, filename: 'bank.tsv');
    expect(bank.format, 'tsv');
    expect(bank.delimiter, '\t');
    expect(bank.words.map((word) => word.english), ['apple', 'river']);
    expect(bank.duplicateWords, ['Apple']);
    expect(bank.issues.any((issue) => issue.row == 5), isTrue);
  });

  test('JSON import reports malformed rows and duplicates', () {
    const source = '''
    {
      "name": "Dup",
      "words": [
        {"word": "apple", "meaning": "苹果"},
        {"word": "apple", "meaning": "苹果"},
        {"word": "river"},
        "nope"
      ]
    }
    ''';
    final bank = importer.parseJson(source);
    expect(bank.words, hasLength(1));
    expect(bank.duplicateCount, 1);
    expect(bank.malformedCount, 2);
  });

  test('CSV template starts with a UTF-8 BOM', () {
    final template = const CsvTemplate().build();
    expect(template.startsWith('\uFEFF'), isTrue);
    expect(template, contains('word,phonetic,meaning,unit,group'));
  });
}
