import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';

class FamiliarFilterScreen extends StatefulWidget {
  const FamiliarFilterScreen({
    super.key,
    required this.controller,
    required this.unitIndex,
  });

  final AppController controller;
  final int unitIndex;

  @override
  State<FamiliarFilterScreen> createState() => _FamiliarFilterScreenState();
}

class _FamiliarFilterScreenState extends State<FamiliarFilterScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.controller.unitWords(widget.unitIndex);
    final selected = words
        .where((word) => widget.controller.stateOf(word.id).isFamiliar)
        .length;
    return Scaffold(
      appBar: AppBar(
        title: Text('Unit ${widget.unitIndex + 1} familiar filter'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Mark words the learner can already pronounce and explain. '
              '熟词：能快速读出并说出中文。Selected: $selected / ${words.length}',
              key: const Key('familiar-filter-hint'),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: words.length,
              itemBuilder: (context, index) {
                final word = words[index];
                final familiar = widget.controller.stateOf(word.id).isFamiliar;
                return SwitchListTile(
                  key: Key('familiar-${word.english}'),
                  title: Text(word.english),
                  subtitle: Text(word.phonetic ?? word.chinese),
                  value: familiar,
                  onChanged: (value) =>
                      widget.controller.setFamiliar(word.id, value),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
