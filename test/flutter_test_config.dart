import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadFont(String family, String path) async {
  final bytes = await File(path).readAsBytes();
  final loader = FontLoader(family)
    ..addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
  await loader.load();
}

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  final noto = FontLoader('NotoSansSC')
    ..addFont(rootBundle.load('assets/fonts/NotoSansSC-Regular.ttf'));
  await noto.load();

  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ??
      '/home/ubuntu/sdk/flutter';
  final materialIcons =
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(materialIcons).existsSync()) {
    await _loadFont('MaterialIcons', materialIcons);
  }

  const fallbackFonts = {
    'Noto Sans': '/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf',
    'DejaVu Sans': '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
    'Roboto': null,
  };
  for (final entry in fallbackFonts.entries) {
    final path = entry.value ??
        '$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf';
    if (File(path).existsSync()) {
      await _loadFont(entry.key, path);
    }
  }

  await testMain();
}
