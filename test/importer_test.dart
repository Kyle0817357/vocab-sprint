import 'package:flutter_test/flutter_test.dart';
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
}
