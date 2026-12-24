class Incident {
  final String id;
  final String stateId;
  final String code;
  final String name;
  final String stateName;
  final String disasterName;
  final int level;
  final String status;
  final String? openedAt;
  final String? openedByName;

  Incident({
    required this.id,
    required this.stateId,
    required this.code,
    required this.name,
    required this.stateName,
    required this.disasterName,
    required this.level,
    required this.status,
    required this.openedAt,
    required this.openedByName,
  });

  factory Incident.fromJson(Map<String, dynamic> json) {
    return Incident(
      id: json['id'],
      stateId: json['stateId'],
      code: json['code'] ?? '',
      name: json['name'],
      stateName: json['stateName'],
      disasterName: json['disasterName'],
      level: json['level'],
      status: json['status'],
      openedAt: json['openedAt'],
      openedByName: json['openedByName'],
    );
  }
}

class Numbers {
  final int tasksOpen;
  final int tasksOverdue;
  final int? areasAffected;
  final Map<String, dynamic>? impact;

  Numbers({
    required this.tasksOpen,
    required this.tasksOverdue,
    required this.areasAffected,
    required this.impact,
  });

  factory Numbers.fromJson(Map<String, dynamic> json) {
    return Numbers(
      tasksOpen: json['tasksOpen'],
      tasksOverdue: json['tasksOverdue'],
      areasAffected: json['areasAffected'],
      impact: json['impact'],
    );
  }
}

class District {
  final String name;
  final bool affected;
  final int openTasks;
  final int overdueTasks;

  District({
    required this.name,
    required this.affected,
    required this.openTasks,
    required this.overdueTasks,
  });

  factory District.fromJson(Map<String, dynamic> json) {
    return District(
      name: json['name'],
      affected: json['affected'],
      openTasks: json['openTasks'],
      overdueTasks: json['overdueTasks'],
    );
  }
}

class WarRoom {
  final Incident? incident;
  final Numbers? numbers;
  final List<District> districts;

  WarRoom({
    required this.incident,
    required this.numbers,
    required this.districts,
  });

  factory WarRoom.fromJson(Map<String, dynamic> json) {
    List<District> districts = [];
    for (var districtJson in json['districts']) {
      districts.add(District.fromJson(districtJson));
    }

    return WarRoom(
      incident: json['incident'] == null
          ? null
          : Incident.fromJson(json['incident']),
      numbers: json['numbers'] == null
          ? null
          : Numbers.fromJson(json['numbers']),
      districts: districts,
    );
  }
}
