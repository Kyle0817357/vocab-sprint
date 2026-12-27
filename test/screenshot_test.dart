import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vocab_sprint/app.dart';
import 'package:vocab_sprint/core/shuffle_drill.dart';
import 'package:vocab_sprint/screens/familiar_filter_screen.dart';
import 'package:vocab_sprint/screens/review_screen.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('render polished classroom screenshots', (tester) async {
    final speech = SilentSpeechService();

    final homeController = await seededController(wordCount: 28);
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

    final filterController = await seededController(wordCount: 28);
    await tester.pumpWidget(
      _framed(
        MaterialApp(
          theme: AppTheme.light(),
          home: FamiliarFilterScreen(controller: filterController, unitIndex: 0),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('familiar-row-word2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('familiar-word0')));
    await tester.pumpAndSettle();
    await _save(tester, 'familiar_filter_phone');

    final sessionController = await seededController(wordCount: 28);
    await _setViewport(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _framed(
        MaterialApp(
          theme: AppTheme.light(),
          home: SessionScreen(
            controller: sessionController,
            speech: speech,
            groupIndex: 0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _save(tester, 'session_shuttle_desktop');

    final shuffleController = await seededController(wordCount: 28);
    await _setViewport(tester, const Size(412, 915));
    await tester.pumpWidget(
      _framed(
        MaterialApp(
          theme: AppTheme.light(),
          home: ShuffleScreen(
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

    final checkController = await seededController(wordCount: 28);
    await tester.pumpWidget(
      _framed(
        MaterialApp(
          theme: AppTheme.light(),
          home: WordCheckScreen(controller: checkController, unitIndex: 0),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('check-word1')));
    await tester.pumpAndSettle();
    await _save(tester, 'word_check_phone');

    final reviewController = await seededController(wordCount: 28);
    await reviewController.submitUnitCheck(
      unitIndex: 0,
      unmasteredIds: {'w3'},
    );
    await tester.pumpWidget(
      _framed(
        MaterialApp(
          theme: AppTheme.light(),
          home: ReviewScreen(
            controller: reviewController,
            speech: speech,
            standalone: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _save(tester, 'review_phone');
  });
}
