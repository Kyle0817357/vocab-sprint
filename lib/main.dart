import 'package:flutter/widgets.dart';

import 'app.dart';
import 'data/sqlite_store.dart';
import 'services/speech_service.dart';
import 'state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = SqliteVocabStore();
  final controller = AppController(store: store);
  await controller.initialize();
  final speech = TtsSpeechService();
  await speech.applySettings(rate: controller.speechSettings.rate);
  runApp(
    VocabSprintApp(
      controller: controller,
      speech: speech,
    ),
  );
}
