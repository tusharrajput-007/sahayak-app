import 'package:material_ui/material_ui.dart';
import 'package:sahayak/components/lookup_dropdown.dart';
import 'package:sahayak/components/retry_message.dart';
import 'package:sahayak/components/task_tile.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/services/api.dart';
import 'package:sahayak/models/lookup.dart';
import 'package:sahayak/models/task.dart';
import 'package:sahayak/models/user.dart';
import 'package:sahayak/models/war_room.dart';
import 'package:sahayak/screens/login_screen.dart';
import 'package:sahayak/screens/task_form_screen.dart';
import 'package:sahayak/screens/task_screen.dart';
import 'package:sahayak/services/task_service.dart';
import 'package:sahayak/task_constants.dart';

class TasksScreen extends StatefulWidget {
  final User user;
  final Incident incident;

  const TasksScreen({super.key, required this.user, required this.incident});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  TaskBoard? board;
  String assignee = kAllAssignees;
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> loadTasks() async {
    try {
      TaskBoard data = await TaskService().getBoard(widget.incident.id);
      if (!mounted) return;
      setState(() {
        board = data;
        errorMessage = '';
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      String message = errorText(e);
      if (message == kSessionEndedMessage) {
        openLoginScreen(context, message);
        return;
      }
      setState(() {
        errorMessage = message;
        isLoading = false;
      });
    }
  }

  void tryAgain() {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });
    loadTasks();
  }

  void openTask(String taskId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TaskScreen(taskId: taskId)),
    );
    // The status may have changed there
    loadTasks();
  }

  void openForm() async {
    TaskDetail? saved = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskFormScreen(incident: widget.incident),
      ),
    );
    // null means the user went back without saving
    if (saved == null || !mounted) return;

    TaskCard task = saved.task;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Task ${task.code} created. ${task.ownerName} $kOwnerTold',
        ),
      ),
    );
    openTask(task.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tasks')),
      body: buildBody(),
      floatingActionButton: board != null && board!.canCreate
          ? FloatingActionButton(
              onPressed: openForm,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage.isNotEmpty) {
      return RetryMessage(message: errorMessage, onRetry: tryAgain);
    }

    TaskBoard board = this.board!;
    List<LookupItem> people = [
      LookupItem(id: kAllAssignees, label: 'All'),
      LookupItem(id: kMeAssignee, label: 'Me'),
      ...board.otherOwners(widget.user.id),
    ];
    // The chosen owner may have no tasks left after a refresh
    String chosen = people.any((person) => person.id == assignee)
        ? assignee
        : kAllAssignees;
    String? ownerId = chosen;
    if (chosen == kAllAssignees) {
      ownerId = null;
    } else if (chosen == kMeAssignee) {
      ownerId = widget.user.id;
    }

    return RefreshIndicator(
      onRefresh: loadTasks,
      child: ListView(
        padding: const EdgeInsets.all(12.0),
        children: [
          LookupDropdown(
            label: 'Assigned to',
            items: people,
            value: chosen,
            onChanged: (value) => setState(() => assignee = value!),
          ),
          if (board.tasks.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 100.0),
              child: Text(
                kNoTasks,
                textAlign: TextAlign.center,
                style: kHeadingStyle,
              ),
            )
          else
            for (String status in kTaskStatuses)
              ...buildStatusGroup(
                status,
                board.tasksOf(ownerId, status),
                ownerId,
              ),
        ],
      ),
    );
  }

  List<Widget> buildStatusGroup(
    String status,
    List<TaskCard> tasks,
    String? ownerId,
  ) {
    return [
      kFieldGap,
      Text(
        '${kTaskStatusLabels[status]} (${tasks.length})',
        style: kHeadingStyle,
      ),
      if (tasks.isEmpty)
        Text(
          ownerId == null ? kNoTasksHere : kNoneAssignedHere,
          style: kSmallGreyStyle,
        ),
      for (TaskCard task in tasks)
        TaskTile(task: task, onTap: () => openTask(task.id)),
    ];
  }
}
