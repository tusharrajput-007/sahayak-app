import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/formatters.dart';
import 'package:sahayak/models/war_room.dart';

class IncidentHeader extends StatelessWidget {
  final Incident incident;

  const IncidentHeader({super.key, required this.incident});

  @override
  Widget build(BuildContext context) {
    String status = kIncidentStatusLabels[incident.status] ?? incident.status;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(incident.name, style: kHeadingStyle),
            Text(
              '${incident.code} · ${incident.disasterName} · ${incident.stateName}',
              style: kSmallGreyStyle,
            ),
            const SizedBox(height: 8.0),
            Text('LEVEL ${incident.level} · $status', style: kBadgeStyle),
            const SizedBox(height: 8.0),
            if (incident.openedAt != null)
              Text('Opened ${formatDateTime(incident.openedAt!)}'),
            if (incident.openedByName != null)
              Text('by ${incident.openedByName}', style: kSmallGreyStyle),
          ],
        ),
      ),
    );
  }
}
