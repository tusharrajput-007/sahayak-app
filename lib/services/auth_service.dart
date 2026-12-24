import 'package:sahayak/models/user.dart';
import 'package:sahayak/services/api.dart';

class AuthService {
  Future<User> login(String email, String password) async {
    Map<String, dynamic> data = await apiPost('/auth/login', {
      'email': email,
      'password': password,
    });
    accessToken = data['accessToken'];
    return User.fromJson(data['user']);
  }

  // Logs in again with the token saved on the phone; null means the user has to log in
  Future<User?> restoreLogin() async {
    await loadRefreshCookie();
    Map<String, dynamic>? data = await refreshLogin();
    if (data == null) {
      return null;
    }
    return User.fromJson(data['user']);
  }

  Future<void> logout() async {
    try {
      await apiPost('/auth/logout', {});
    } catch (e) {
      // Logout still happens on the phone even if the server call fails
    }
    await forgetLogin();
  }
}
