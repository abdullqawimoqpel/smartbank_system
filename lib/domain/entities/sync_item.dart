import 'dart:convert';

class SyncItem {
  final int id;
  final String entityType;
  final String entityId;
  final String operation; // 'insert', 'update', 'delete'
  final Map<String, dynamic> data;
  final DateTime createdAt;
  final int retryCount;

  SyncItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.data,
    required this.createdAt,
    this.retryCount = 0,
  });

  String get dataJson => jsonEncode(data);

  factory SyncItem.fromMap(Map<String, dynamic> map) {
    return SyncItem(
      id: map['id'],
      entityType: map['entityType'],
      entityId: map['entityId'],
      operation: map['operation'],
      data: jsonDecode(map['data']),
      createdAt: DateTime.parse(map['createdAt']),
      retryCount: map['retryCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'entityType': entityType,
      'entityId': entityId,
      'operation': operation,
      'data': dataJson,
      'createdAt': createdAt.toIso8601String(),
      'retryCount': retryCount,
    };
  }

  bool get shouldRetry => retryCount < 5;
}
