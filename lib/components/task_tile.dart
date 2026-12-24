import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/formatters.dart';
import 'package:sahayak/models/task.dart';

class TaskTile extends StatelessWidget {
  final TaskCard task;
  final VoidCallback onTap;

  const TaskTile({super.key, required this.task, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text('${task.code} · ${task.title}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${task.ownerName} · ${task.districtName}'),
            Text(
              formatDateTime(task.dueAt),
              style: task.isOverdue(DateTime.now()) ? kErrorStyle : null,
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
