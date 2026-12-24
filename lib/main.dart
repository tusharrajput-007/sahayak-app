import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/models/user.dart';
import 'package:sahayak/screens/login_screen.dart';
import 'package:sahayak/screens/war_room_screen.dart';
import 'package:sahayak/services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // If the user logged in before and did not log out, open the War Room straight away
  User? user = await AuthService().restoreLogin();
  runApp(SahayakApp(user: user));
}

class SahayakApp extends StatelessWidget {
  final User? user;

  const SahayakApp({super.key, this.user});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SAHAYAK',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: kAppColour),
      home: user == null ? const LoginScreen() : WarRoomScreen(user: user!),
    );
  }
}
