import 'package:sahayak/models/war_room.dart';
import 'package:sahayak/services/api.dart';

class WarRoomService {
  Future<WarRoom> getWarRoom() async {
    return WarRoom.fromJson(await apiGet('/war-room'));
  }
}
