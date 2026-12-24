import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/formatters.dart';
import 'package:sahayak/meeting_constants.dart';
import 'package:sahayak/models/meeting.dart';

class MeetingTile extends StatelessWidget {
  final Meeting meeting;
  final VoidCallback onTap;

  const MeetingTile({super.key, required this.meeting, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(meeting.title),
        subtitle: Text(formatDateTime(meeting.startAt)),
        trailing: Text(
          kMeetingStatusLabels[meeting.status] ?? meeting.status,
          style: kBadgeStyle,
        ),
        onTap: onTap,
      ),
    );
  }
}
