class BundledBankAsset {
  const BundledBankAsset({
    required this.assetPath,
    required this.source,
    required this.fallbackName,
  });

  final String assetPath;
  final String source;
  final String fallbackName;
}

const bundledBankAssets = [
  BundledBankAsset(
    assetPath: 'assets/wordbanks/elementary_core.json',
    source: 'bundled:elementary',
    fallbackName: '小学核心基础（示例 84 词）',
  ),
  BundledBankAsset(
    assetPath: 'assets/wordbanks/middle_school_core.json',
    source: 'bundled:middle',
    fallbackName: '初中高频核心（示例 84 词）',
  ),
  BundledBankAsset(
    assetPath: 'assets/wordbanks/high_school_cet4.json',
    source: 'bundled:high',
    fallbackName: '高中与四级基础（示例 84 词）',
  ),
];
