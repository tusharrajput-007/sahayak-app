import 'package:material_ui/material_ui.dart';
import 'package:sahayak/components/district_tile.dart';
import 'package:sahayak/components/incident_header.dart';
import 'package:sahayak/components/number_card.dart';
import 'package:sahayak/components/retry_message.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/services/api.dart';
import 'package:sahayak/models/user.dart';
import 'package:sahayak/models/war_room.dart';
import 'package:sahayak/screens/login_screen.dart';
import 'package:sahayak/screens/meetings_screen.dart';
import 'package:sahayak/screens/tasks_screen.dart';
import 'package:sahayak/services/auth_service.dart';
import 'package:sahayak/services/war_room_service.dart';

class WarRoomScreen extends StatefulWidget {
  final User user;

  const WarRoomScreen({super.key, required this.user});

  @override
  State<WarRoomScreen> createState() => _WarRoomScreenState();
}

class _WarRoomScreenState extends State<WarRoomScreen> {
  WarRoom? warRoom;
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadWarRoom();
  }

  Future<void> loadWarRoom() async {
    try {
      WarRoom data = await WarRoomService().getWarRoom();
      setState(() {
        warRoom = data;
        errorMessage = '';
        isLoading = false;
      });
    } catch (e) {
      String message = errorText(e);
      if (message == kSessionEndedMessage) {
        goToLogin(message);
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
    loadWarRoom();
  }

  void logout() async {
    await AuthService().logout();
    goToLogin('');
  }

  void goToLogin(String message) {
    if (!mounted) return;
    openLoginScreen(context, message);
  }

  void openMeetings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MeetingsScreen(user: widget.user),
      ),
    );
  }

  void openTasks(Incident incident) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            TasksScreen(user: widget.user, incident: incident),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Incident? incident = warRoom?.incident;

    return Scaffold(
      appBar: AppBar(
        title: const Text('War Room'),
        actions: [
          IconButton(icon: const Icon(Icons.groups), onPressed: openMeetings),
          // Tasks belong to an operation center, so no button without one
          if (incident != null)
            IconButton(
              icon: const Icon(Icons.task_alt),
              onPressed: () => openTasks(incident),
            ),
          IconButton(icon: const Icon(Icons.logout), onPressed: logout),
        ],
      ),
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

    return RefreshIndicator(
      onRefresh: loadWarRoom,
      child: ListView(
        padding: const EdgeInsets.all(12.0),
        children: [
          Text(
            'Logged in as ${widget.user.name} (${widget.user.role})',
            style: kSmallGreyStyle,
          ),
          kFieldGap,
          if (warRoom!.incident == null)
            const Padding(
              padding: EdgeInsets.only(top: 100.0),
              child: Text(
                'No active operation center',
                textAlign: TextAlign.center,
                style: kHeadingStyle,
              ),
            )
          else ...[
            IncidentHeader(incident: warRoom!.incident!),
            kFieldGap,
            const Text('Key numbers', style: kHeadingStyle),
            buildNumbers(warRoom!.numbers!),
            kFieldGap,
            const Text('Districts', style: kHeadingStyle),
            for (District district in sortedDistricts())
              DistrictTile(district: district),
          ],
        ],
      ),
    );
  }

  Widget buildNumbers(Numbers numbers) {
    List<NumberCard> cards = [
      NumberCard(label: 'Open tasks', value: numbers.tasksOpen),
      NumberCard(label: 'Overdue tasks', value: numbers.tasksOverdue),
      NumberCard(label: 'Districts affected', value: numbers.areasAffected),
    ];

    // impact is null when this user may not see reports
    Map<String, dynamic>? impact = numbers.impact;
    if (impact != null) {
      cards.addAll([
        NumberCard(
          label: 'People affected',
          value: impact['populationAffected'],
        ),
        NumberCard(label: 'People in camps', value: impact['peopleInCamps']),
        NumberCard(label: 'Relief camps', value: impact['reliefCamps']),
        NumberCard(label: 'Lives lost', value: impact['livesLost']),
        NumberCard(label: 'Missing', value: impact['missing']),
        NumberCard(label: 'Houses damaged', value: impact['housesDamaged']),
      ]);
    }

    return GridView.count(
      crossAxisCount: 2,
      childAspectRatio: 2.2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: cards,
    );
  }

  // Affected districts first, then the rest
  List<District> sortedDistricts() {
    List<District> affected = [];
    List<District> others = [];
    for (District district in warRoom!.districts) {
      if (district.affected) {
        affected.add(district);
      } else {
        others.add(district);
      }
    }
    return affected + others;
  }
}
