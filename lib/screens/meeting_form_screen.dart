import 'package:material_ui/material_ui.dart';
import 'package:sahayak/components/date_time_field.dart';
import 'package:sahayak/components/lookup_dropdown.dart';
import 'package:sahayak/components/retry_message.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/services/api.dart';
import 'package:sahayak/meeting_constants.dart';
import 'package:sahayak/models/lookup.dart';
import 'package:sahayak/models/meeting.dart';
import 'package:sahayak/screens/login_screen.dart';
import 'package:sahayak/services/lookup_service.dart';
import 'package:sahayak/services/meeting_service.dart';

class MeetingFormScreen extends StatefulWidget {
  const MeetingFormScreen({super.key});

  @override
  State<MeetingFormScreen> createState() => _MeetingFormScreenState();
}

class _MeetingFormScreenState extends State<MeetingFormScreen> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();

  List<LookupItem> states = [];
  List<LookupItem> disasterTypes = [];
  List<LookupItem> teams = [];
  List<LookupItem> editors = [];
  List<LookupItem> users = [];

  String? stateId;
  String? disasterTypeId;
  String? teamId;
  String? editorUserId;
  List<String> memberIds = [];
  late DateTime startAt;
  late DateTime endAt;

  bool isLoading = true;
  bool isSaving = false;
  String loadError = '';
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    // Like the web: the next whole hour, for one hour
    DateTime now = DateTime.now();
    startAt = DateTime(now.year, now.month, now.day, now.hour + 1);
    endAt = startAt.add(kDefaultMeetingLength);
    loadLookups();
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  Future<void> loadLookups() async {
    try {
      List<LookupItem> stateList = await LookupService().getStates();
      List<LookupItem> typeList = await LookupService().getDisasterTypes();
      if (!mounted) return;
      setState(() {
        states = stateList;
        disasterTypes = typeList;
        loadError = '';
        isLoading = false;
      });
    } catch (e) {
      showError(e, onLoad: true);
    }
  }

  void tryAgain() {
    setState(() {
      isLoading = true;
      loadError = '';
    });
    loadLookups();
  }

  // Teams, editors and users all belong to the chosen state
  void chooseState(String? id) async {
    setState(() {
      stateId = id;
      teamId = null;
      editorUserId = null;
      memberIds = [];
      teams = [];
      editors = [];
      users = [];
    });
    if (id == null) return;

    try {
      List<LookupItem> teamList = await LookupService().getTeams(id);
      List<LookupItem> editorList = await LookupService().getEditors(id);
      List<LookupItem> userList = await LookupService().getUsers(id);
      // The user may have picked another state while this one was loading
      if (!mounted || stateId != id) return;
      setState(() {
        teams = teamList;
        editors = editorList;
        users = userList;
      });
    } catch (e) {
      showError(e);
    }
  }

  // Moving the start keeps the meeting's length, like the web form
  void changeStart(DateTime value) {
    Duration length = endAt.difference(startAt);
    if (length <= Duration.zero) {
      length = kDefaultMeetingLength;
    }
    setState(() {
      startAt = value;
      endAt = value.add(length);
    });
  }

  void toggleMember(String id, bool? checked) {
    setState(() {
      if (checked == true) {
        memberIds.add(id);
      } else {
        memberIds.remove(id);
      }
    });
  }

  void save() async {
    setState(() => errorMessage = '');
    bool fieldsOk = formKey.currentState!.validate();

    String problem = '';
    if (!endAt.isAfter(startAt)) {
      problem = kEndAfterStart;
    } else if (memberIds.isEmpty) {
      problem = kAddMember;
    }
    if (!fieldsOk || problem.isNotEmpty) {
      setState(() => errorMessage = problem);
      return;
    }

    setState(() => isSaving = true);
    try {
      MeetingSaved saved = await MeetingService().create({
        'title': titleController.text.trim(),
        'stateId': stateId,
        'disasterTypeId': disasterTypeId,
        'teamId': teamId,
        'startAt': startAt.toUtc().toIso8601String(),
        'endAt': endAt.toUtc().toIso8601String(),
        'memberIds': memberIds,
        'guests': [],
        'videoProvider': kVideoProvider,
        'videoLink': null,
        'editorUserId': editorUserId,
        'startNow': false,
      });
      if (!mounted) return;
      Navigator.pop(context, saved);
    } catch (e) {
      showError(e);
    }
  }

  void showError(Object e, {bool onLoad = false}) {
    if (!mounted) return;
    String message = errorText(e);
    if (message == kSessionEndedMessage) {
      openLoginScreen(context, message);
      return;
    }
    setState(() {
      if (onLoad) {
        loadError = message;
        isLoading = false;
      } else {
        errorMessage = message;
        isSaving = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule meeting')),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (loadError.isNotEmpty) {
      return RetryMessage(message: loadError, onRetry: tryAgain);
    }

    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          TextFormField(
            controller: titleController,
            maxLength: kTitleMaxLength,
            decoration: kInputDecoration.copyWith(labelText: 'Title'),
            validator: (value) =>
                value == null || value.trim().isEmpty ? kTitleRequired : null,
          ),
          kFieldGap,
          DateTimeField(label: 'Start', value: startAt, onChanged: changeStart),
          DateTimeField(
            label: 'End',
            value: endAt,
            onChanged: (value) => setState(() => endAt = value),
          ),
          kFieldGap,
          LookupDropdown(
            label: 'State',
            items: states,
            value: stateId,
            onChanged: chooseState,
            requiredMessage: kStateRequired,
          ),
          kFieldGap,
          LookupDropdown(
            label: 'Type of Disaster',
            items: disasterTypes,
            value: disasterTypeId,
            onChanged: (value) => setState(() => disasterTypeId = value),
            requiredMessage: kDisasterTypeRequired,
          ),
          kFieldGap,
          LookupDropdown(
            label: 'Response team (optional)',
            items: teams,
            value: teamId,
            onChanged: (value) => setState(() => teamId = value),
          ),
          kFieldGap,
          LookupDropdown(
            label: 'Editor of the minutes (optional)',
            items: editors,
            value: editorUserId,
            onChanged: (value) => setState(() => editorUserId = value),
          ),
          kFieldGap,
          Text('Members (${memberIds.length} selected)', style: kHeadingStyle),
          if (users.isEmpty)
            Text(
              stateId == null ? kSelectStateFirst : kNoUsers,
              style: kSmallGreyStyle,
            ),
          for (LookupItem user in users)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(user.label),
              value: memberIds.contains(user.id),
              onChanged: (checked) => toggleMember(user.id, checked),
            ),
          kFieldGap,
          if (errorMessage.isNotEmpty) Text(errorMessage, style: kErrorStyle),
          kFieldGap,
          ElevatedButton(
            onPressed: isSaving ? null : save,
            child: isSaving
                ? const CircularProgressIndicator()
                : const Text('Schedule'),
          ),
        ],
      ),
    );
  }
}
