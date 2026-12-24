import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/meeting_constants.dart';

class RejectDialog extends StatefulWidget {
  final String suggestionText;

  const RejectDialog({super.key, required this.suggestionText});

  @override
  State<RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<RejectDialog> {
  final reasonController = TextEditingController();

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reject suggestion'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.suggestionText),
          kFieldGap,
          TextField(
            controller: reasonController,
            maxLength: kRejectReasonMaxLength,
            decoration: kInputDecoration.copyWith(
              labelText: 'Reason (optional)',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, reasonController.text.trim()),
          child: const Text('Reject'),
        ),
      ],
    );
  }
}
