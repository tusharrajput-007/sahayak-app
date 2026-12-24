import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sahayak/components/meeting_info_card.dart';
import 'package:sahayak/components/text_dialog.dart';
import 'package:sahayak/components/retry_message.dart';
import 'package:sahayak/components/suggestion_tile.dart';
import 'package:sahayak/components/transcript_line_text.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/formatters.dart';
import 'package:sahayak/meeting_constants.dart';
import 'package:sahayak/models/meeting.dart';
import 'package:sahayak/screens/login_screen.dart';
import 'package:sahayak/services/meeting_service.dart';
import 'package:url_launcher/url_launcher.dart';

class MeetingScreen extends StatefulWidget {
  final String meetingId;

  const MeetingScreen({super.key, required this.meetingId});

  @override
  State<MeetingScreen> createState() => _MeetingScreenState();
}

class _MeetingScreenState extends State<MeetingScreen> {
  MeetingRoom? room;
  bool isLoading = true;
  bool isBusy = false;
  String errorMessage = '';
  Timer? pollTimer;

  @override
  void initState() {
    super.initState();
    loadRoom();
  }

  @override
  void dispose() {
    pollTimer?.cancel();
    super.dispose();
  }

  Future<void> loadRoom() async {
    try {
      MeetingRoom data = await MeetingService().getRoom(widget.meetingId);
      if (!mounted) return;
      setState(() {
        room = data;
        errorMessage = '';
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      String message = e.toString().replaceFirst('Exception: ', '');
      if (message == kSessionEndedMessage) {
        openLoginScreen(context, message);
        return;
      }
      // Keep showing the last data if one poll fails (a short network drop)
      if (room == null) {
        setState(() {
          errorMessage = message;
          isLoading = false;
        });
        return;
      }
    }
    pollAgainIfLive();
  }

  // One timer at a time, started after each load, so slow calls never overlap
  void pollAgainIfLive() {
    pollTimer?.cancel();
    if (room!.meeting.status == kLiveStatus) {
      pollTimer = Timer(
        const Duration(seconds: kLiveMeetingPollSeconds),
        loadRoom,
      );
    }
  }

  void tryAgain() {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });
    loadRoom();
  }

  void runAction(Future<void> Function() action) async {
    setState(() => isBusy = true);
    try {
      await action();
      await loadRoom();
    } catch (e) {
      if (!mounted) return;
      String message = e.toString().replaceFirst('Exception: ', '');
      if (message == kSessionEndedMessage) {
        openLoginScreen(context, message);
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
    if (!mounted) return;
    setState(() => isBusy = false);
  }

  void sendMinutes(String meetingId) {
    runAction(() async {
      int people = await MeetingService().sendMinutes(meetingId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$kMinutesSentPrefix $people people.')),
      );
    });
  }

  void join(String link) async {
    bool opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(link),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(kCannotOpenLink)));
    }
  }

  void reject(Suggestion suggestion) async {
    String? reason = await showDialog<String>(
      context: context,
      builder: (context) => TextDialog(
        title: 'Reject suggestion',
        message: suggestion.text,
        label: 'Reason (optional)',
        buttonText: 'Reject',
        maxLength: kRejectReasonMaxLength,
      ),
    );
    // null means the user pressed Cancel
    if (reason == null) return;
    runAction(() => MeetingService().reject(suggestion.id, reason));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meeting')),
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

    MeetingRoom room = this.room!;
    MeetingService service = MeetingService();

    return RefreshIndicator(
      onRefresh: loadRoom,
      child: ListView(
        padding: const EdgeInsets.all(12.0),
        children: [
          MeetingInfoCard(room: room),
          if (room.videoLink != null)
            ElevatedButton(
              onPressed: () => join(room.videoLink!),
              child: const Text('Join'),
            ),
          if (room.canStart)
            ElevatedButton(
              onPressed: isBusy
                  ? null
                  : () => runAction(() => service.start(room.meeting.id)),
              child: const Text('Start'),
            ),
          if (room.canEnd)
            ElevatedButton(
              onPressed: isBusy
                  ? null
                  : () => runAction(() => service.end(room.meeting.id)),
              child: const Text('End'),
            ),
          kFieldGap,
          const Text('Live transcript', style: kHeadingStyle),
          if (room.transcript.isEmpty && room.drafts.isEmpty)
            const Text(kNoTranscript, style: kSmallGreyStyle),
          for (TranscriptLine line in room.transcript)
            TranscriptLineText(line: line),
          for (TranscriptLine line in room.drafts)
            TranscriptLineText(line: line, isDraft: true),
          kFieldGap,
          const Text('AI suggestions', style: kHeadingStyle),
          if (room.suggestions.isEmpty)
            const Text(kNoSuggestions, style: kSmallGreyStyle),
          for (Suggestion suggestion in room.suggestions)
            SuggestionTile(
              suggestion: suggestion,
              showButtons: room.canReview,
              onApprove: isBusy
                  ? null
                  : () => runAction(() => service.approve(suggestion)),
              onReject: isBusy ? null : () => reject(suggestion),
            ),
          kFieldGap,
          const Text('Minutes', style: kHeadingStyle),
          const Text('Decisions', style: kSubtitleStyle),
          buildMinutes(room.decisions),
          const Text('Action items', style: kSubtitleStyle),
          buildMinutes(room.actions),
          if (room.minutesSentAt != null)
            Text(
              '$kMinutesLastSent ${formatDateTime(room.minutesSentAt!)}',
              style: kSmallGreyStyle,
            ),
          if (room.canShare &&
              (room.decisions.isNotEmpty || room.actions.isNotEmpty))
            ElevatedButton(
              onPressed: isBusy ? null : () => sendMinutes(room.meeting.id),
              child: const Text('Send minutes'),
            ),
        ],
      ),
    );
  }

  Widget buildMinutes(List<Suggestion> items) {
    if (items.isEmpty) {
      return const Text(kNoneApproved, style: kSmallGreyStyle);
    }
    return Column(
      children: [
        for (Suggestion item in items) SuggestionTile(suggestion: item),
      ],
    );
  }
}
