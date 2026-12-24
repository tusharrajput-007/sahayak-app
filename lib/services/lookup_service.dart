import 'package:sahayak/models/lookup.dart';
import 'package:sahayak/services/api.dart';

class LookupService {
  Future<List<LookupItem>> getStates() => getLookup('/lookups/states');

  Future<List<LookupItem>> getDisasterTypes() =>
      getLookup('/lookups/disaster-types');

  Future<List<LookupItem>> getTeams(String stateId) =>
      getLookup('/lookups/response-teams?stateId=$stateId');

  Future<List<LookupItem>> getUsers(String stateId) =>
      getLookup('/lookups/users?stateId=$stateId');

  Future<List<LookupItem>> getDepartments(String stateId) =>
      getLookup('/lookups/departments?stateId=$stateId');

  Future<List<LookupItem>> getDistricts(String stateId) =>
      getLookup('/lookups/districts?stateId=$stateId');

  Future<List<LookupItem>> getEditors(String stateId) =>
      getLookup('/meetings/editors?stateId=$stateId');

  Future<List<LookupItem>> getLookup(String path) async {
    List<dynamic> data = await apiGet(path);
    return [for (var json in data) LookupItem.fromJson(json)];
  }
}
