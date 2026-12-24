import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/screens/login_screen.dart';

void main() {
  runApp(const SahayakApp());
}

class SahayakApp extends StatelessWidget {
  const SahayakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SAHAYAK',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: kAppColour),
      home: const LoginScreen(),
    );
  }
}
