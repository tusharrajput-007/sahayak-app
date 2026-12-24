import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/models/war_room.dart';

class DistrictTile extends StatelessWidget {
  final District district;

  const DistrictTile({super.key, required this.district});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          Icons.location_on,
          color: district.affected ? Colors.red : Colors.grey,
        ),
        title: Text(district.name),
        subtitle: district.affected
            ? const Text('Affected', style: kBadgeStyle)
            : null,
        trailing: Text(
          '${district.openTasks} open · ${district.overdueTasks} overdue',
          style: kSmallGreyStyle,
        ),
      ),
    );
  }
}
