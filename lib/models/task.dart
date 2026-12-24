import 'package:sahayak/models/lookup.dart';
import 'package:sahayak/task_constants.dart';

class TaskCard {
  final String id;
  final String code;
  final String title;
  final String status;
  final String dueAt;
  final String? blockedReason;
  final String ownerId;
  final String ownerName;
  final String districtName;
  final String departmentName;

  TaskCard({
    required this.id,
    required this.code,
    required this.title,
    required this.status,
    required this.dueAt,
    required this.blockedReason,
    required this.ownerId,
    required this.ownerName,
    required this.districtName,
    required this.departmentName,
  });

  factory TaskCard.fromJson(Map<String, dynamic> json) {
    return TaskCard(
      id: json['id'],
      code: json['code'],
      title: json['title'],
      status: json['status'],
      dueAt: json['dueAt'],
      blockedReason: json['blockedReason'],
      ownerId: json['owner']['id'],
      ownerName: json['owner']['name'],
      districtName: json['district']['name'],
      departmentName: json['department']['name'],
    );
  }

  // Same rule as the web: past the deadline and not done
  bool isOverdue(DateTime now) {
    return status != kDoneStatus && DateTime.parse(dueAt).isBefore(now);
  }
}

class TaskBoard {
  final List<TaskCard> tasks;
  final bool canCreate;

  TaskBoard({required this.tasks, required this.canCreate});

  factory TaskBoard.fromJson(Map<String, dynamic> json) {
    return TaskBoard(
      tasks: [for (var item in json['tasks']) TaskCard.fromJson(item)],
      canCreate: json['can']['create'],
    );
  }

  // ownerId null means everyone's tasks
  List<TaskCard> tasksOf(String? ownerId, String status) {
    return [
      for (TaskCard task in tasks)
        if ((ownerId == null || task.ownerId == ownerId) &&
            task.status == status)
          task,
    ];
  }

  // Everyone else who owns a task on this board, once each, sorted by name
  List<LookupItem> otherOwners(String myId) {
    Map<String, String> owners = {
      for (TaskCard task in tasks)
        if (task.ownerId != myId) task.ownerId: task.ownerName,
    };
    List<LookupItem> items = [
      for (var owner in owners.entries)
        LookupItem(id: owner.key, label: owner.value),
    ];
    items.sort((a, b) => a.label.compareTo(b.label));
    return items;
  }
}

class TaskComment {
  final String author;
  final bool byOwner;
  final String text;
  final String at;

  TaskComment({
    required this.author,
    required this.byOwner,
    required this.text,
    required this.at,
  });

  factory TaskComment.fromJson(Map<String, dynamic> json) {
    return TaskComment(
      author: json['author'],
      byOwner: json['byOwner'],
      text: json['text'],
      at: json['at'],
    );
  }
}

class TaskDetail {
  final TaskCard task;
  final String? description;
  final String? doneNote;
  final String? sourceMeetingTitle;
  final List<TaskComment> comments;
  final List<String> nextStatuses;
  final bool canComment;

  TaskDetail({
    required this.task,
    required this.description,
    required this.doneNote,
    required this.sourceMeetingTitle,
    required this.comments,
    required this.nextStatuses,
    required this.canComment,
  });

  factory TaskDetail.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? sourceMeeting = json['sourceMeeting'];
    return TaskDetail(
      task: TaskCard.fromJson(json),
      description: json['description'],
      doneNote: json['doneNote'],
      sourceMeetingTitle: sourceMeeting?['title'],
      comments: [for (var item in json['comments']) TaskComment.fromJson(item)],
      nextStatuses: List<String>.from(json['nextStatuses']),
      canComment: json['can']['comment'],
    );
  }
}
