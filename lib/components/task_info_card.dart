import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/formatters.dart';
import 'package:sahayak/models/task.dart';
import 'package:sahayak/task_constants.dart';

class TaskInfoCard extends StatelessWidget {
  final TaskDetail detail;

  const TaskInfoCard({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    TaskCard task = detail.task;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.code, style: kSmallGreyStyle),
            Text(task.title, style: kHeadingStyle),
            const SizedBox(height: 8.0),
            Text(
              kTaskStatusLabels[task.status] ?? task.status,
              style: kBadgeStyle,
            ),
            const SizedBox(height: 8.0),
            if (detail.description != null) Text(detail.description!),
            const SizedBox(height: 8.0),
            Text('Owner: ${task.ownerName}'),
            Text('District: ${task.districtName}'),
            Text('Department: ${task.departmentName}'),
            Text(
              'Deadline: ${formatDateTime(task.dueAt)}',
              style: task.isOverdue(DateTime.now()) ? kErrorStyle : null,
            ),
            if (detail.sourceMeetingTitle != null)
              Text('From meeting: ${detail.sourceMeetingTitle}'),
            if (task.status == kBlockedStatus && task.blockedReason != null)
              Text('Blocked: ${task.blockedReason}', style: kErrorStyle),
            if (detail.doneNote != null) Text('Done: ${detail.doneNote}'),
          ],
        ),
      ),
    );
  }
}
