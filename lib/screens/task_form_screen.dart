import 'package:material_ui/material_ui.dart';
import 'package:sahayak/components/date_time_field.dart';
import 'package:sahayak/components/lookup_dropdown.dart';
import 'package:sahayak/components/retry_message.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/services/api.dart';
import 'package:sahayak/models/lookup.dart';
import 'package:sahayak/models/task.dart';
import 'package:sahayak/models/war_room.dart';
import 'package:sahayak/screens/login_screen.dart';
import 'package:sahayak/services/lookup_service.dart';
import 'package:sahayak/services/task_service.dart';
import 'package:sahayak/task_constants.dart';

class TaskFormScreen extends StatefulWidget {
  final Incident incident;

  const TaskFormScreen({super.key, required this.incident});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  List<LookupItem> departments = [];
  List<LookupItem> districts = [];
  List<LookupItem> users = [];

  String? departmentId;
  String? districtId;
  String? ownerUserId;
  late DateTime dueAt;

  bool isLoading = true;
  bool isSaving = false;
  String loadError = '';
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    // Like the web: one hour after the next whole hour
    DateTime now = DateTime.now();
    dueAt = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour + 1,
    ).add(kDefaultTaskDue);
    loadLookups();
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> loadLookups() async {
    String stateId = widget.incident.stateId;
    try {
      List<LookupItem> departmentList = await LookupService().getDepartments(
        stateId,
      );
      List<LookupItem> districtList = await LookupService().getDistricts(
        stateId,
      );
      List<LookupItem> userList = await LookupService().getUsers(stateId);
      if (!mounted) return;
      setState(() {
        departments = departmentList;
        districts = districtList;
        users = userList;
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

  String? validateTitle(String? value) {
    if (value == null || value.trim().length < kTaskTitleMinLength) {
      return kTaskTitleTooShort;
    }
    return null;
  }

  void save() async {
    setState(() => errorMessage = '');
    bool fieldsOk = formKey.currentState!.validate();

    String problem = dueAt.isAfter(DateTime.now()) ? '' : kDeadlineInFuture;
    if (!fieldsOk || problem.isNotEmpty) {
      setState(() => errorMessage = problem);
      return;
    }

    String description = descriptionController.text.trim();
    setState(() => isSaving = true);
    try {
      TaskDetail saved = await TaskService().create({
        'incidentId': widget.incident.id,
        'title': titleController.text.trim(),
        'description': description.isEmpty ? null : description,
        'departmentId': departmentId,
        'districtId': districtId,
        'ownerUserId': ownerUserId,
        'dueAt': dueAt.toUtc().toIso8601String(),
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
      appBar: AppBar(title: const Text('New task')),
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
            maxLength: kTaskTitleMaxLength,
            decoration: kInputDecoration.copyWith(labelText: 'Title'),
            validator: validateTitle,
          ),
          kFieldGap,
          TextFormField(
            controller: descriptionController,
            maxLength: kTaskDescriptionMaxLength,
            maxLines: 3,
            decoration: kInputDecoration.copyWith(
              labelText: 'Description (optional)',
            ),
          ),
          kFieldGap,
          LookupDropdown(
            label: 'Department',
            items: departments,
            value: departmentId,
            onChanged: (value) => setState(() => departmentId = value),
            requiredMessage: kDepartmentRequired,
          ),
          kFieldGap,
          LookupDropdown(
            label: 'District',
            items: districts,
            value: districtId,
            onChanged: (value) => setState(() => districtId = value),
            requiredMessage: kDistrictRequired,
          ),
          kFieldGap,
          LookupDropdown(
            label: 'Owner',
            items: users,
            value: ownerUserId,
            onChanged: (value) => setState(() => ownerUserId = value),
            requiredMessage: kOwnerRequired,
          ),
          kFieldGap,
          DateTimeField(
            label: 'Deadline',
            value: dueAt,
            onChanged: (value) => setState(() => dueAt = value),
          ),
          kFieldGap,
          if (errorMessage.isNotEmpty) Text(errorMessage, style: kErrorStyle),
          kFieldGap,
          ElevatedButton(
            onPressed: isSaving ? null : save,
            child: isSaving
                ? const CircularProgressIndicator()
                : const Text('Create task'),
          ),
        ],
      ),
    );
  }
}
