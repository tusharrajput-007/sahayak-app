import 'package:sahayak/meeting_constants.dart';

class Meeting {
  final String id;
  final String title;
  final String startAt;
  final String status;

  Meeting({
    required this.id,
    required this.title,
    required this.startAt,
    required this.status,
  });

  factory Meeting.fromJson(Map<String, dynamic> json) {
    return Meeting(
      id: json['id'],
      title: json['title'],
      startAt: json['startAt'],
      status: json['status'],
    );
  }
}

class TranscriptLine {
  final String speaker;
  final String text;

  TranscriptLine({required this.speaker, required this.text});

  factory TranscriptLine.fromJson(Map<String, dynamic> json) {
    return TranscriptLine(speaker: json['speaker'], text: json['text']);
  }
}

class Suggestion {
  final String id;
  final String kind;
  final String text;
  final String? ownerId;
  final String? ownerName;
  final String? heardOwnerName;
  final String? dueAt;
  final String? districtId;

  Suggestion({
    required this.id,
    required this.kind,
    required this.text,
    required this.ownerId,
    required this.ownerName,
    required this.heardOwnerName,
    required this.dueAt,
    required this.districtId,
  });

  factory Suggestion.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? owner = json['owner'];
    Map<String, dynamic>? district = json['district'];
    return Suggestion(
      id: json['id'],
      kind: json['kind'],
      text: json['text'],
      ownerId: owner?['id'],
      ownerName: owner?['name'],
      heardOwnerName: json['ownerName'],
      dueAt: json['dueAt'],
      districtId: district?['id'],
    );
  }
}

class MeetingRoom {
  final Meeting meeting;
  final String? videoLink;
  final String botStatus;
  final String? botError;
  final String? aiError;
  final List<TranscriptLine> transcript;
  final List<TranscriptLine> drafts;
  final List<Suggestion> suggestions;
  final List<Suggestion> decisions;
  final List<Suggestion> actions;
  final bool canStart;
  final bool canEnd;
  final bool canReview;
  final bool canShare;
  final String? minutesSentAt;

  MeetingRoom({
    required this.meeting,
    required this.videoLink,
    required this.botStatus,
    required this.botError,
    required this.aiError,
    required this.transcript,
    required this.drafts,
    required this.suggestions,
    required this.decisions,
    required this.actions,
    required this.canStart,
    required this.canEnd,
    required this.canReview,
    required this.canShare,
    required this.minutesSentAt,
  });

  factory MeetingRoom.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> meeting = json['meeting'];
    Map<String, dynamic> minutes = json['minutes'];
    return MeetingRoom(
      meeting: Meeting.fromJson(meeting),
      videoLink: meeting['videoLink'],
      botStatus: meeting['botStatus'],
      botError: meeting['botError'],
      aiError: meeting['aiError'],
      transcript: [
        for (var line in json['transcript']) TranscriptLine.fromJson(line),
      ],
      drafts: [for (var line in json['drafts']) TranscriptLine.fromJson(line)],
      suggestions: [
        for (var item in json['suggestions']) Suggestion.fromJson(item),
      ],
      decisions: [
        for (var item in minutes['decisions']) Suggestion.fromJson(item),
      ],
      actions: [for (var item in minutes['actions']) Suggestion.fromJson(item)],
      canStart: json['can']['start'],
      canEnd: json['can']['end'],
      canReview: json['can']['review'],
      canShare: json['can']['share'],
      minutesSentAt: meeting['momSentAt'],
    );
  }
}

class MeetingSaved {
  final String id;
  final int notifiedPeople;
  final List<String> notifiedChannels;
  final String? videoFailed;

  MeetingSaved({
    required this.id,
    required this.notifiedPeople,
    required this.notifiedChannels,
    required this.videoFailed,
  });

  factory MeetingSaved.fromJson(Map<String, dynamic> json) {
    return MeetingSaved(
      id: json['id'],
      notifiedPeople: json['notified']['people'],
      notifiedChannels: List<String>.from(json['notified']['channels']),
      videoFailed: json['videoFailed'],
    );
  }

  // "7 people notified by Email and SMS.", as the web says it
  String notifiedText() {
    if (notifiedPeople == 0) {
      return kNobodyNotified;
    }
    String who =
        '$notifiedPeople ${notifiedPeople == 1 ? 'person' : 'people'} notified';
    if (notifiedChannels.isEmpty) {
      return '$who in SAHAYAK.';
    }
    return '$who by ${notifiedChannels.join(' and ')}.';
  }
}
