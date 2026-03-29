import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';


import '../domain/entities/session.dart';

/// خدمة تسجيل جلسات المستخدم لتحليل السلوك
class SessionRecorderService {
  final FlutterSecureStorage _storage;
  Session? _currentSession;

  SessionRecorderService({
    required FlutterSecureStorage storage,
  })  : _storage = storage;

  void startSession(String userId) {
    _currentSession = Session(
      id: const Uuid().v4(),
      userId: userId,
      startTime: DateTime.now(),
      events: [],
    );
  }

  void recordEvent(String type, Map<String, dynamic> data) {
    if (_currentSession == null) return;
    _currentSession!.events.add(SessionEvent(
      type: type,
      data: data,
      timestamp: DateTime.now(),
    ));
  }

  Future<void> endSession() async {
    if (_currentSession == null) return;
    _currentSession!.endTime = DateTime.now();
    _currentSession!.duration = _currentSession!.endTime!
        .difference(_currentSession!.startTime);
    await _saveSession(_currentSession!);
    _currentSession = null;
  }

  Future<void> _saveSession(Session session) async {
    final sessions = await _getSessions(session.userId);
    sessions.add(session);
    if (sessions.length > 10) sessions.removeAt(0);
    await _storage.write(
      key: 'sessions_${session.userId}',
      value: jsonEncode(sessions.map((s) => s.toJson()).toList()),
    );
  }

  Future<List<Session>> _getSessions(String userId) async {
    final data = await _storage.read(key: 'sessions_$userId');
    if (data == null) return [];
    final List<dynamic> list = jsonDecode(data);
    return list.map((j) => Session.fromJson(j)).toList();
  }

  Future<List<Session>> getSessions(String userId) => _getSessions(userId);
}
