import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'services/speech_service.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';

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
      theme: AppTheme.light(),
      themeMode: ThemeMode.light,
      home: HomeShell(controller: controller, speech: speech),
    );
  }
}
