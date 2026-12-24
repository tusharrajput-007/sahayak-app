import 'package:sahayak/models/task.dart';
import 'package:sahayak/services/api.dart';
import 'package:sahayak/task_constants.dart';

class TaskService {
  Future<TaskBoard> getBoard(String incidentId) async {
    return TaskBoard.fromJson(await apiGet('/tasks?incidentId=$incidentId'));
  }

  Future<TaskDetail> getTask(String taskId) async {
    return TaskDetail.fromJson(await apiGet('/tasks/$taskId'));
  }

  Future<TaskDetail> create(Map<String, dynamic> body) async {
    return TaskDetail.fromJson(await apiPost('/tasks', body));
  }

  // Blocked sends its words as the reason, every other status as a note
  Future<void> changeStatus(String taskId, String status, String? text) async {
    await apiPost('/tasks/$taskId/status', {
      'status': status,
      if (status == kBlockedStatus) 'reason': text else 'note': text,
    });
  }

  Future<void> addComment(String taskId, String text) async {
    await apiPost('/tasks/$taskId/comments', {'text': text});
  }
}
