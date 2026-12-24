import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/formatters.dart';
import 'package:sahayak/meeting_constants.dart';
import 'package:sahayak/models/meeting.dart';

class MeetingInfoCard extends StatelessWidget {
  final MeetingRoom room;

  const MeetingInfoCard({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    Meeting meeting = room.meeting;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(meeting.title, style: kHeadingStyle),
            Text(formatDateTime(meeting.startAt), style: kSmallGreyStyle),
            const SizedBox(height: 8.0),
            Text(
              kMeetingStatusLabels[meeting.status] ?? meeting.status,
              style: kBadgeStyle,
            ),
            const SizedBox(height: 8.0),
            SelectableText(room.videoLink ?? kNoVideoLink),
            Text(kBotStatusLabels[room.botStatus] ?? room.botStatus),
            if (room.botError != null) Text(room.botError!, style: kErrorStyle),
            if (room.aiError != null) Text(room.aiError!, style: kErrorStyle),
          ],
        ),
      ),
    );
  }
}
