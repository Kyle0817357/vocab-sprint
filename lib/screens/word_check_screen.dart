import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';

class WordCheckScreen extends StatefulWidget {
  const WordCheckScreen({
    super.key,
    required this.controller,
    required this.unitIndex,
  });

  final AppController controller;
  final int unitIndex;

  @override
  State<WordCheckScreen> createState() => _WordCheckScreenState();
}

class _WordCheckScreenState extends State<WordCheckScreen> {
  final Set<String> _unmastered = {};

  @override
  Widget build(BuildContext context) {
    final words = widget.controller.unitWords(widget.unitIndex);
    return Scaffold(
      appBar: AppBar(
        title: Text('Unit ${widget.unitIndex + 1} word check'),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Mark words that are not yet mastered. They enter the priority review queue. '
              '请标记未掌握的单词并提交。',
              key: Key('word-check-hint'),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: words.length,
              itemBuilder: (context, index) {
                final word = words[index];
                final checked = _unmastered.contains(word.id);
                return CheckboxListTile(
                  key: Key('check-${word.english}'),
                  title: Text(word.english),
                  subtitle: Text(word.chinese),
                  value: checked,
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _unmastered.add(word.id);
                      } else {
                        _unmastered.remove(word.id);
                      }
                    });
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text('Selected: ${_unmastered.length}',
                    key: const Key('word-check-count')),
                const Spacer(),
                FilledButton(
                  onPressed: () async {
                    await widget.controller.submitUnitCheck(
                      unitIndex: widget.unitIndex,
                      unmasteredIds: _unmastered,
                    );
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: const Text('Submit'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
