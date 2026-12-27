import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'services/speech_service.dart';
import 'state/app_controller.dart';

class VocabSprintApp extends StatelessWidget {
  const VocabSprintApp({
    super.key,
    required this.controller,
    required this.speech,
  });

  final AppController controller;
  final SpeechService speech;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vocab Sprint',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F6E56),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F6E56),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: HomeShell(controller: controller, speech: speech),
    );
  }
}
