import 'package:material_ui/material_ui.dart';
import 'package:sahayak/models/meeting.dart';

class TranscriptLineText extends StatelessWidget {
  final TranscriptLine line;
  final bool isDraft;

  const TranscriptLineText({
    super.key,
    required this.line,
    this.isDraft = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Text.rich(
        TextSpan(
          style: TextStyle(color: isDraft ? Colors.grey : null),
          children: [
            TextSpan(
              text: '${line.speaker}: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: line.text),
          ],
        ),
      ),
    );
  }
}
