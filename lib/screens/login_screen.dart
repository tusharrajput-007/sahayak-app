import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/services/api.dart';
import 'package:sahayak/models/user.dart';
import 'package:sahayak/screens/war_room_screen.dart';
import 'package:sahayak/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  final String message;

  const LoginScreen({super.key, this.message = ''});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    errorMessage = widget.message;
  }

  void login() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      User user = await AuthService().login(
        emailController.text.trim(),
        passwordController.text,
      );
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => WarRoomScreen(user: user)),
      );
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = errorText(e);
      });
    }
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    if (!value.contains('@')) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    return null;
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 60.0),
                const Text(
                  'SAHAYAK',
                  textAlign: TextAlign.center,
                  style: kTitleStyle,
                ),
                const Text(
                  'Emergency Operations Console',
                  textAlign: TextAlign.center,
                  style: kSubtitleStyle,
                ),
                const SizedBox(height: 40.0),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: kInputDecoration.copyWith(labelText: 'Email'),
                  validator: validateEmail,
                ),
                kFieldGap,
                TextFormField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: kInputDecoration.copyWith(labelText: 'Password'),
                  validator: validatePassword,
                ),
                kFieldGap,
                ElevatedButton(
                  onPressed: isLoading ? null : login,
                  child: isLoading
                      ? const SizedBox(
                          height: 20.0,
                          width: 20.0,
                          child: CircularProgressIndicator(strokeWidth: 2.0),
                        )
                      : const Text('Login'),
                ),
                kFieldGap,
                Text(
                  errorMessage,
                  textAlign: TextAlign.center,
                  style: kErrorStyle,
                ),
                const SizedBox(height: 60.0),
                const Text(
                  'Developed and maintained by\nVelocity Software Solutions Private Limited',
                  textAlign: TextAlign.center,
                  style: kFooterStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Clears every open screen so Back cannot return to a screen that needs a login
void openLoginScreen(BuildContext context, String message) {
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (context) => LoginScreen(message: message)),
    (route) => false,
  );
}
