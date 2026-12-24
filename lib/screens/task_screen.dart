import 'package:material_ui/material_ui.dart';
import 'package:sahayak/components/retry_message.dart';
import 'package:sahayak/components/task_info_card.dart';
import 'package:sahayak/components/text_dialog.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/services/api.dart';
import 'package:sahayak/formatters.dart';
import 'package:sahayak/models/task.dart';
import 'package:sahayak/screens/login_screen.dart';
import 'package:sahayak/services/task_service.dart';
import 'package:sahayak/task_constants.dart';

class TaskScreen extends StatefulWidget {
  final String taskId;

  const TaskScreen({super.key, required this.taskId});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  final commentController = TextEditingController();

  TaskDetail? detail;
  bool isLoading = true;
  bool isBusy = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadTask();
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  Future<void> loadTask() async {
    try {
      TaskDetail data = await TaskService().getTask(widget.taskId);
      if (!mounted) return;
      setState(() {
        detail = data;
        errorMessage = '';
        isLoading = false;
      });
    } catch (e) {
      showError(e);
    }
  }

  void tryAgain() {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });
    loadTask();
  }

  void runAction(Future<void> Function() action) async {
    setState(() => isBusy = true);
    try {
      await action();
      await loadTask();
    } catch (e) {
      showError(e);
    }
    if (!mounted) return;
    setState(() => isBusy = false);
  }

  // Before the task has loaded the error fills the screen, after that it shows in a SnackBar
  void showError(Object e) {
    if (!mounted) return;
    String message = errorText(e);
    if (message == kSessionEndedMessage) {
      openLoginScreen(context, message);
      return;
    }
    if (detail == null) {
      setState(() {
        errorMessage = message;
        isLoading = false;
      });
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String actionLabel(String from, String to) {
    if (from == kBlockedStatus) {
      return kUnblockLabel;
    }
    return kTaskActionLabels[to] ?? to;
  }

  // Blocked needs a reason and Done may take a note; the other moves need no words
  void move(String status) async {
    String? text;
    if (status == kBlockedStatus || status == kDoneStatus) {
      bool blocked = status == kBlockedStatus;
      String title = 'Move to ${kTaskStatusLabels[status]}';
      text = await showDialog<String>(
        context: context,
        builder: (context) => TextDialog(
          title: title,
          message: blocked ? kBlockedReasonHint : kDoneNoteHint,
          label: blocked ? 'Reason' : 'Note (optional)',
          buttonText: title,
          maxLength: kTaskNoteMaxLength,
          minLength: blocked ? kBlockedReasonMinLength : 0,
        ),
      );
      // null means the user pressed Cancel
      if (text == null) return;
    }
    runAction(() => TaskService().changeStatus(widget.taskId, status, text));
  }

  void sendComment() {
    String text = commentController.text.trim();
    if (text.isEmpty) return;
    runAction(() async {
      await TaskService().addComment(widget.taskId, text);
      commentController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Task')),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage.isNotEmpty) {
      return RetryMessage(message: errorMessage, onRetry: tryAgain);
    }

    TaskDetail detail = this.detail!;

    return RefreshIndicator(
      onRefresh: loadTask,
      child: ListView(
        padding: const EdgeInsets.all(12.0),
        children: [
          TaskInfoCard(detail: detail),
          for (String status in detail.nextStatuses)
            ElevatedButton(
              onPressed: isBusy ? null : () => move(status),
              child: Text(actionLabel(detail.task.status, status)),
            ),
          kFieldGap,
          const Text('Comments', style: kHeadingStyle),
          if (detail.comments.isEmpty)
            const Text(kNoComments, style: kSmallGreyStyle),
          for (TaskComment comment in detail.comments)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(comment.text),
              subtitle: Text(
                '${comment.author}${comment.byOwner ? ' (owner)' : ''} · ${formatDateTime(comment.at)}',
              ),
            ),
          if (detail.canComment) ...[
            TextField(
              controller: commentController,
              maxLength: kTaskCommentMaxLength,
              maxLines: 2,
              decoration: kInputDecoration.copyWith(
                labelText: 'Write a comment',
              ),
            ),
            ElevatedButton(
              onPressed: isBusy ? null : sendComment,
              child: const Text('Send'),
            ),
          ],
        ],
      ),
    );
  }
}
