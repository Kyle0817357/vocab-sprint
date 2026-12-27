import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vocab_sprint/app.dart';
import 'package:vocab_sprint/core/shuffle_drill.dart';
import 'package:vocab_sprint/screens/familiar_filter_screen.dart';
import 'package:vocab_sprint/screens/print_screen.dart';
import 'package:vocab_sprint/screens/report_settings_screen.dart';
import 'package:vocab_sprint/screens/review_screen.dart';
import 'package:vocab_sprint/screens/wordbank_manager_screen.dart';
import 'package:vocab_sprint/screens/session_screen.dart';
import 'package:vocab_sprint/screens/shuffle_screen.dart';
import 'package:vocab_sprint/screens/word_check_screen.dart';
import 'package:vocab_sprint/services/speech_service.dart';
import 'package:vocab_sprint/theme/app_theme.dart';

import 'support.dart';

const _shotKey = Key('screenshot-root');

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _save(WidgetTester tester, String name) async {
  final directory = Directory('docs/screenshots');
  if (!directory.existsSync()) {
    directory.createSync(recursive: true);
  }
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shotKey),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('docs/screenshots/$name.png').writeAsBytesSync(
      bytes!.buffer.asUint8List(),
    );
  });
}

Widget _framed(Widget child) {
  return RepaintBoundary(
    key: _shotKey,
    child: child,
  );
}

MaterialApp _shotApp(Widget home) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('render polished classroom screenshots', (tester) async {
    final speech = SilentSpeechService();

    final homeController = await screenshotController();
    await _setViewport(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _framed(VocabSprintApp(controller: homeController, speech: speech)),
    );
    await tester.pumpAndSettle();
    await _save(tester, 'home_desktop');

    await _setViewport(tester, const Size(412, 915));
    await tester.pumpWidget(
      _framed(VocabSprintApp(controller: homeController, speech: speech)),
    );
    await tester.pumpAndSettle();
    await _save(tester, 'home_phone');

    final filterController = await screenshotController();
    await tester.pumpWidget(
      _framed(
        _shotApp(
          FamiliarFilterScreen(controller: filterController, unitIndex: 0),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('familiar-row-window')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('familiar-apple')));
    await tester.pumpAndSettle();
    await _save(tester, 'familiar_filter_phone');

    final sessionController = await screenshotController();
    await _setViewport(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _framed(
        _shotApp(
          SessionScreen(
            controller: sessionController,
            speech: speech,
            groupIndex: 0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _save(tester, 'session_shuttle_desktop');

    final shuffleController = await screenshotController();
    await _setViewport(tester, const Size(412, 915));
    await tester.pumpWidget(
      _framed(
        _shotApp(
          ShuffleScreen(
            controller: shuffleController,
            speech: speech,
            scale: ShuffleScale.seven,
            groupIndex: 0,
            unitIndex: 0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _save(tester, 'shuffle_phone');

    final checkController = await screenshotController();
    await tester.pumpWidget(
      _framed(
        _shotApp(
          WordCheckScreen(controller: checkController, unitIndex: 0),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('check-river')));
    await tester.pumpAndSettle();
    await _save(tester, 'word_check_phone');

    final reviewController = await screenshotController();
    await tester.pumpWidget(
      _framed(
        _shotApp(
          ReviewScreen(
            controller: reviewController,
            speech: speech,
            standalone: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _save(tester, 'review_phone');

    final importController = await screenshotController();
    await _setViewport(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _framed(
        _shotApp(WordbankManagerScreen(controller: importController)),
      ),
    );
    await tester.pumpAndSettle();
    await _save(tester, 'import_desktop');

    final printController = await screenshotController();
    await tester.pumpWidget(
      _framed(
        _shotApp(PrintScreen(controller: printController)),
      ),
    );
    await tester.pumpAndSettle();
    await _save(tester, 'print_desktop');

    final reportController = await screenshotController();
    await _setViewport(tester, const Size(412, 915));
    await tester.pumpWidget(
      _framed(
        _shotApp(
          ReportSettingsScreen(
            controller: reportController,
            speech: speech,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _save(tester, 'report_phone');
  });
}
