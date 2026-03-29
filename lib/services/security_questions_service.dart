import '../core/error/result.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

class SecurityQuestionsService {
  final FlutterSecureStorage _storage;

  SecurityQuestionsService({required FlutterSecureStorage storage}) : _storage = storage;

  Future<Result<void>> saveSecurityQuestions(String userId, Map<String, String> questions) async {
    try {
      await _storage.write(key: 'security_questions_$userId', value: jsonEncode(questions));
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  Future<Result<bool>> verifyAnswer(String userId, String question, String answer) async {
    try {
      final stored = await _storage.read(key: 'security_questions_$userId');
      if (stored == null) return Failure('No security questions found');
      final Map<String, dynamic> questions = jsonDecode(stored);
      final storedAnswer = questions[question];
      return Success(storedAnswer?.toLowerCase() == answer.toLowerCase());
    } catch (e) {
      return Failure(e.toString());
    }
  }

  Future<Result<List<String>>> getQuestions(String userId) async {
    try {
      final stored = await _storage.read(key: 'security_questions_$userId');
      if (stored == null) return const Success([]);
      final Map<String, dynamic> questions = jsonDecode(stored);
      return Success(questions.keys.toList());
    } catch (e) {
      return Failure(e.toString());
    }
  }
}
