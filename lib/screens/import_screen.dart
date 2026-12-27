import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import 'wordbank_manager_screen.dart';

/// Kept as a thin alias so older entry points still open the v0.3 manager.
class ImportScreen extends StatelessWidget {
  const ImportScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return WordbankManagerScreen(controller: controller);
  }
}
