import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';

class TextDialog extends StatefulWidget {
  final String title;
  final String message;
  final String label;
  final String buttonText;
  final int maxLength;
  final int minLength;

  const TextDialog({
    super.key,
    required this.title,
    required this.message,
    required this.label,
    required this.buttonText,
    required this.maxLength,
    this.minLength = 0,
  });

  @override
  State<TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<TextDialog> {
  final textController = TextEditingController();

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String text = textController.text.trim();

    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.message),
          kFieldGap,
          TextField(
            controller: textController,
            maxLength: widget.maxLength,
            decoration: kInputDecoration.copyWith(labelText: widget.label),
            // Rebuild so the button turns on once the text is long enough
            onChanged: (value) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: text.length < widget.minLength
              ? null
              : () => Navigator.pop(context, text),
          child: Text(widget.buttonText),
        ),
      ],
    );
  }
}
