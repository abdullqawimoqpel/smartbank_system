import 'package:uuid/uuid.dart';
import '../data/repositories/hybrid_account_repository.dart';
import 'notification_service.dart';

/// خدمة جمع ملاحظات المستخدمين
class UserFeedbackService {
  final HybridAccountRepository _repository;
  final NotificationService _notificationService;

  UserFeedbackService({
    required HybridAccountRepository repository,
    required NotificationService notificationService,
  })  : _repository = repository,
        _notificationService = notificationService;

  Future<void> submitFeedback({
    required String userId,
    required FeedbackType type,
    required String message,
    double? rating,
    List<String>? tags,
  }) async {
    final feedback = UserFeedback(
      id: const Uuid().v4(),
      userId: userId,
      type: type,
      message: message,
      rating: rating,
      tags: tags ?? [],
      timestamp: DateTime.now(),
    );
    await _saveFeedback(feedback);
    await _notificationService.sendLocalNotification(
      title: 'Thank You!',
      body: 'Your feedback has been received and will help us improve.',
    );
    if (rating != null && rating <= 2) {
      await _offerSupport(userId);
    }
  }

  Future<void> _offerSupport(String userId) async {
    await _notificationService.sendLocalNotification(
      title: 'Need Help?',
      body: 'We noticed you had a poor experience. Our support team is here to help.',
    );
  }

  Future<List<UserFeedback>> getUserFeedback(String userId) async {
    return await _getFeedback(userId: userId);
  }

  Future<FeedbackSummary> getFeedbackSummary() async {
    final allFeedback = await _getFeedback();
    final total = allFeedback.length;
    final ratings = allFeedback.where((f) => f.rating != null).map((f) => f.rating!).toList();
    final avgRating = ratings.isEmpty ? 0.0 : ratings.reduce((a, b) => a + b) / ratings.length;
    final typeCount = <FeedbackType, int>{};
    for (var fb in allFeedback) {
      typeCount[fb.type] = (typeCount[fb.type] ?? 0) + 1;
    }
    return FeedbackSummary(
      total: total,
      averageRating: avgRating,
      typeDistribution: typeCount,
    );
  }

  Future<void> _saveFeedback(UserFeedback feedback) async {
    // TODO: حفظ في قاعدة البيانات
  }

  Future<List<UserFeedback>> _getFeedback({String? userId}) async {
    // TODO: استرجاع من قاعدة البيانات
    return [];
  }
}

class UserFeedback {
  final String id;
  final String userId;
  final FeedbackType type;
  final String message;
  final double? rating;
  final List<String> tags;
  final DateTime timestamp;

  UserFeedback({
    required this.id,
    required this.userId,
    required this.type,
    required this.message,
    this.rating,
    required this.tags,
    required this.timestamp,
  });
}

enum FeedbackType { bug, feature, improvement, general }

class FeedbackSummary {
  final int total;
  final double averageRating;
  final Map<FeedbackType, int> typeDistribution;

  FeedbackSummary({
    required this.total,
    required this.averageRating,
    required this.typeDistribution,
  });
}
