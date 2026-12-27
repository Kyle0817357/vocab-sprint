/// Excel-friendly CSV template. The UTF-8 BOM keeps Chinese glosses readable
/// when the file is opened by double-clicking in Windows Excel.
class CsvTemplate {
  const CsvTemplate();

  static const bom = '\uFEFF';
  static const header = 'word,phonetic,meaning,unit,group';

  String build() {
    return '$bom$header\n'
        'apple,/ˈæpl/,苹果,1,1\n'
        'river,/ˈrɪvər/,河流,1,1\n'
        'window,/ˈwɪndoʊ/,窗户,1,1\n';
  }
}
