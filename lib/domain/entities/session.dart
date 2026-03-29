class Session {
  final String id;
  final String userId;
  final DateTime startTime;
  DateTime? endTime;
  Duration? duration;
  List<SessionEvent> events;

  Session({
    required this.id,
    required this.userId,
    required this.startTime,
    this.endTime,
    this.duration,
    required this.events,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime?.toIso8601String(),
    'duration': duration?.inSeconds,
    'events': events.map((e) => e.toJson()).toList(),
  };

  factory Session.fromJson(Map<String, dynamic> json) => Session(
    id: json['id'],
    userId: json['userId'],
    startTime: DateTime.parse(json['startTime']),
    endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
    duration: json['duration'] != null ? Duration(seconds: json['duration']) : null,
    events: (json['events'] as List).map((e) => SessionEvent.fromJson(e)).toList(),
  );
}

class SessionEvent {
  final String type;
  final Map<String, dynamic> data;
  final DateTime timestamp;

  SessionEvent({
    required this.type,
    required this.data,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'type': type,
    'data': data,
    'timestamp': timestamp.toIso8601String(),
  };

  factory SessionEvent.fromJson(Map<String, dynamic> json) => SessionEvent(
    type: json['type'],
    data: json['data'],
    timestamp: DateTime.parse(json['timestamp']),
  );
}
