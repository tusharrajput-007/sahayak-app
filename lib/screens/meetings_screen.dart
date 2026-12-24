import 'package:material_ui/material_ui.dart';
import 'package:sahayak/components/meeting_tile.dart';
import 'package:sahayak/components/retry_message.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/services/api.dart';
import 'package:sahayak/meeting_constants.dart';
import 'package:sahayak/models/meeting.dart';
import 'package:sahayak/models/user.dart';
import 'package:sahayak/screens/login_screen.dart';
import 'package:sahayak/screens/meeting_form_screen.dart';
import 'package:sahayak/screens/meeting_screen.dart';
import 'package:sahayak/services/meeting_service.dart';

class MeetingsScreen extends StatefulWidget {
  final User user;

  const MeetingsScreen({super.key, required this.user});

  @override
  State<MeetingsScreen> createState() => _MeetingsScreenState();
}

class _MeetingsScreenState extends State<MeetingsScreen> {
  List<Meeting> meetings = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadMeetings();
  }

  Future<void> loadMeetings() async {
    try {
      List<Meeting> data = await MeetingService().getMeetings();
      if (!mounted) return;
      setState(() {
        meetings = data;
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
    loadMeetings();
  }

  void openMeeting(String meetingId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MeetingScreen(meetingId: meetingId),
      ),
    );
    // The meeting may have been started or ended there
    loadMeetings();
  }

  void openForm() async {
    MeetingSaved? saved = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MeetingFormScreen()),
    );
    // null means the user went back without saving
    if (saved == null || !mounted) return;

    String message = '$kMeetingScheduled ${saved.notifiedText()}';
    if (saved.videoFailed != null) {
      message = '$kMeetLinkFailed ${saved.notifiedText()}';
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    openMeeting(saved.id);
  }

  @override
  Widget build(BuildContext context) {
    bool canCreate = widget.user.permissions.contains(
      kMeetingsCreatePermission,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Meetings')),
      body: buildBody(),
      floatingActionButton: canCreate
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

    return RefreshIndicator(
      onRefresh: loadMeetings,
      child: ListView(
        padding: const EdgeInsets.all(12.0),
        children: [
          if (meetings.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 100.0),
              child: Text(
                kNoMeetings,
                textAlign: TextAlign.center,
                style: kHeadingStyle,
              ),
            ),
          for (Meeting meeting in meetings)
            MeetingTile(meeting: meeting, onTap: () => openMeeting(meeting.id)),
        ],
      ),
    );
  }
}
