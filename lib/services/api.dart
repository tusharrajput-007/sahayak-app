import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sahayak/constants.dart';
import 'package:sahayak/services/auth_service.dart';

Future<dynamic> apiGet(String path) async {
  http.Response response;
  try {
    response = await http.get(
      Uri.parse('$kBaseUrl$path'),
      headers: {'Authorization': 'Bearer $accessToken'},
    );
  } catch (e) {
    throw Exception(kNoInternetMessage);
  }
  return readData(response);
}

Future<dynamic> apiPost(String path, Map<String, dynamic> body) async {
  http.Response response;
  try {
    response = await http.post(
      Uri.parse('$kBaseUrl$path'),
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );
  } catch (e) {
    throw Exception(kNoInternetMessage);
  }
  return readData(response);
}

dynamic readData(http.Response response) {
  if (response.statusCode == 401) {
    throw Exception(kSessionEndedMessage);
  }

  Map<String, dynamic> body = jsonDecode(response.body);

  // 200 = OK, 201 = created
  if (response.statusCode != 200 && response.statusCode != 201) {
    // A form error names each field that is wrong; show those instead of the general message
    Map<String, dynamic>? fields = body['error']['fields'];
    if (fields != null && fields.isNotEmpty) {
      throw Exception(fields.values.join('\n'));
    }
    throw Exception(body['error']['message']);
  }

  return body['data'];
}
