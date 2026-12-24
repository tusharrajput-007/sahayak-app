import 'package:sahayak/meeting_constants.dart';
import 'package:sahayak/models/meeting.dart';
import 'package:sahayak/services/api.dart';

class MeetingService {
  Future<List<Meeting>> getMeetings() async {
    List<dynamic> data = await apiGet(
      '/meetings?sort=-startAt&pageSize=$kMeetingListPageSize',
    );
    return [for (var json in data) Meeting.fromJson(json)];
  }

  Future<MeetingRoom> getRoom(String meetingId) async {
    return MeetingRoom.fromJson(await apiGet('/meetings/$meetingId/room'));
  }

  Future<MeetingSaved> create(Map<String, dynamic> body) async {
    return MeetingSaved.fromJson(await apiPost('/meetings', body));
  }

  Future<void> start(String meetingId) async {
    await apiPost('/meetings/$meetingId/start', {'simulate': false});
  }

  Future<void> end(String meetingId) async {
    await apiPost('/meetings/$meetingId/end', {});
  }

  // The server saves these fields on approve, so send them back unchanged
  Future<void> approve(Suggestion suggestion) async {
    await apiPost('/meeting-suggestions/${suggestion.id}/approve', {
      'text': suggestion.text,
      'ownerUserId': suggestion.ownerId,
      'dueAt': suggestion.dueAt,
      'districtId': suggestion.districtId,
    });
  }

  Future<void> reject(String suggestionId, String reason) async {
    await apiPost('/meeting-suggestions/$suggestionId/reject', {
      'reason': reason.isEmpty ? null : reason,
    });
  }
}
