import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MaterialApp(home: SelectableTextDemo()));

class SelectableTextDemo extends StatefulWidget {
  const SelectableTextDemo({super.key});

  @override
  State<SelectableTextDemo> createState() => _SelectableTextDemoState();
}

class _SelectableTextDemoState extends State<SelectableTextDemo> {
  static const String _copyText = 'Select part of this text, then press Copy.';

  TextSelection _selection = const TextSelection.collapsed(offset: -1);

  Future<void> _copy() async {
    // Copy the selected part, or the whole text if nothing is selected.
    final hasSelection = _selection.isValid && !_selection.isCollapsed;
    final text = hasSelection ? _selection.textInside(_copyText) : _copyText;

    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Copied: $text')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Selectable Text')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Simple selectable text
          const _Heading('SelectableText'),
          const SelectableText(
            'This text is selectable. Long-press and drag to select it.',
            style: TextStyle(fontSize: 20),
          ),

          // 2. Several widgets selectable together
          const _Heading('SelectionArea'),
          const SelectionArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('First line of normal text.'),
                Text('Second line. You can select across both.'),
              ],
            ),
          ),

          // 3. Rich text
          const _Heading('SelectableText.rich'),
          const SelectableText.rich(
            TextSpan(
              text: 'This is selectable rich text. ',
              style: TextStyle(fontSize: 20),
              children: [
                TextSpan(
                  text: 'This part is bold.',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          // 4. Copy with a button
          const _Heading('Copy action'),
          SelectableText(
            _copyText,
            style: const TextStyle(fontSize: 20),
            onSelectionChanged: (selection, cause) => _selection = selection,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: _copy,
              icon: const Icon(Icons.content_copy),
              label: const Text('Copy'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
