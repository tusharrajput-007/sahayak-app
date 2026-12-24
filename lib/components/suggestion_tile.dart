import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/meeting_constants.dart';
import 'package:sahayak/models/meeting.dart';

class SuggestionTile extends StatelessWidget {
  final Suggestion suggestion;
  final bool showButtons;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const SuggestionTile({
    super.key,
    required this.suggestion,
    this.showButtons = false,
    this.onApprove,
    this.onReject,
  });

  // The matched user, else the name as heard in the meeting
  String ownerText() {
    if (suggestion.ownerName != null) {
      return suggestion.ownerName!;
    }
    if (suggestion.heardOwnerName != null) {
      return '"${suggestion.heardOwnerName}" (not matched)';
    }
    return kNoOwner;
  }

  @override
  Widget build(BuildContext context) {
    String kind = kSuggestionKindLabels[suggestion.kind] ?? suggestion.kind;
    // Decisions have no owner
    String details = suggestion.kind == kActionKind
        ? '$kind · ${ownerText()}'
        : kind;

    return Card(
      child: Column(
        children: [
          ListTile(
            title: Text(suggestion.text),
            subtitle: Text(details, style: kSmallGreyStyle),
          ),
          if (showButtons)
            OverflowBar(
              children: [
                TextButton(onPressed: onReject, child: const Text('Reject')),
                ElevatedButton(
                  onPressed: onApprove,
                  child: const Text('Approve'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
