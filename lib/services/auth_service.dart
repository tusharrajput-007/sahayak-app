import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sahayak/constants.dart';
import 'package:sahayak/models/user.dart';

// The token from login, kept in memory and sent with every call
String? accessToken;

class AuthService {
  Future<User> login(String email, String password) async {
    http.Response response;
    try {
      response = await http.post(
        Uri.parse('$kBaseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
    } catch (e) {
      throw Exception(kNoInternetMessage);
    }

    Map<String, dynamic> body = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(body['error']['message']);
    }

    accessToken = body['data']['accessToken'];
    return User.fromJson(body['data']['user']);
  }

  Future<void> logout() async {
    try {
      await http.post(
        Uri.parse('$kBaseUrl/auth/logout'),
        headers: {'Authorization': 'Bearer $accessToken'},
      );
    } catch (e) {
      // Logout still happens on the phone even if the server call fails
    }
    accessToken = null;
  }
}
