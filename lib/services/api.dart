import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sahayak/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Sent with every call; the server makes it last only 15 minutes
String? accessToken;

// Used to get a new access token; lasts 7 days and is saved on the phone so the login survives closing the app
String? refreshCookie;

// An error the server explained, with a message we can show as it is
class ApiException implements Exception {
  final String message;

  ApiException(this.message);
}

// Anything that is not a server message (no network, a bug) gets a general message
String errorText(Object e) {
  if (e is ApiException) {
    return e.message;
  }
  return kSomethingWentWrongMessage;
}

Future<dynamic> apiGet(String path) {
  return sendRequest('GET', path, null);
}

Future<dynamic> apiPost(String path, Map<String, dynamic> body) {
  return sendRequest('POST', path, body);
}

Future<dynamic> sendRequest(
  String method,
  String path,
  Map<String, dynamic>? body,
) async {
  http.Response response = await callServer(method, path, body);

  // The access token ran out: get a new one once and repeat the call
  if (response.statusCode == 401 &&
      !path.startsWith('/auth/') &&
      await refreshLogin() != null) {
    response = await callServer(method, path, body);
  }

  // On login a 401 means a wrong email or password, so the server's message is shown instead
  if (response.statusCode == 401 && path != '/auth/login') {
    throw ApiException(kSessionEndedMessage);
  }

  Map<String, dynamic> json = jsonDecode(response.body);

  // 200 = OK, 201 = created
  if (response.statusCode != 200 && response.statusCode != 201) {
    // A form error names each field that is wrong; show those instead of the general message
    Map<String, dynamic>? fields = json['error']['fields'];
    if (fields != null && fields.isNotEmpty) {
      throw ApiException(fields.values.join('\n'));
    }
    throw ApiException(json['error']['message']);
  }

  return json['data'];
}

Future<http.Response> callServer(
  String method,
  String path,
  Map<String, dynamic>? body,
) async {
  Uri url = Uri.parse('$kBaseUrl$path');
  Map<String, String> headers = {};
  if (accessToken != null) {
    headers['Authorization'] = 'Bearer $accessToken';
  }
  // Only the login calls need the refresh token
  if (refreshCookie != null && path.startsWith('/auth/')) {
    headers['Cookie'] = refreshCookie!;
  }

  http.Response response;
  if (method == 'GET') {
    response = await http.get(url, headers: headers);
  } else {
    headers['Content-Type'] = 'application/json';
    response = await http.post(url, headers: headers, body: jsonEncode(body));
  }

  await saveRefreshCookie(response.headers['set-cookie']);
  return response;
}

// The server sends a new refresh token on login and on every refresh, and an empty one on logout
Future<void> saveRefreshCookie(String? setCookie) async {
  if (setCookie == null || !setCookie.startsWith('$kRefreshCookieName=')) {
    return;
  }
  // "eeoc_refresh=<token>; Path=/api/auth; HttpOnly ..." -> "eeoc_refresh=<token>"
  String cookie = setCookie.split(';').first;
  if (cookie == '$kRefreshCookieName=') {
    await forgetLogin();
    return;
  }
  refreshCookie = cookie;
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString(kRefreshCookieKey, cookie);
}

Future<void> loadRefreshCookie() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  refreshCookie = prefs.getString(kRefreshCookieKey);
}

Future<void> forgetLogin() async {
  accessToken = null;
  refreshCookie = null;
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.remove(kRefreshCookieKey);
}

Future<Map<String, dynamic>?>? refreshing;

// Returns the new login data, or null if the user has to log in again.
// Two calls can run out at the same time; they share one refresh, as the server accepts each refresh token only once.
Future<Map<String, dynamic>?> refreshLogin() {
  refreshing ??= askForNewToken().whenComplete(() => refreshing = null);
  return refreshing!;
}

Future<Map<String, dynamic>?> askForNewToken() async {
  if (refreshCookie == null) {
    return null;
  }
  try {
    Map<String, dynamic> data = await apiPost('/auth/refresh', {});
    accessToken = data['accessToken'];
    return data;
  } catch (e) {
    return null;
  }
}
