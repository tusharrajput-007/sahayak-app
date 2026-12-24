import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sahayak/constants.dart';
import 'package:sahayak/models/war_room.dart';
import 'package:sahayak/services/auth_service.dart';

class WarRoomService {
  Future<WarRoom> getWarRoom() async {
    http.Response response;
    try {
      response = await http.get(
        Uri.parse('$kBaseUrl/war-room'),
        headers: {'Authorization': 'Bearer $accessToken'},
      );
    } catch (e) {
      throw Exception(kNoInternetMessage);
    }

    if (response.statusCode == 401) {
      throw Exception(kSessionEndedMessage);
    }

    Map<String, dynamic> body = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(body['error']['message']);
    }

    return WarRoom.fromJson(body['data']);
  }
}
