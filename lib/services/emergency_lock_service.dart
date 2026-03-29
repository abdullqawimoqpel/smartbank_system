import '../core/error/result.dart';
import '../data/repositories/hybrid_account_repository.dart';
import 'notification_service.dart';

class EmergencyLockService {
  final HybridAccountRepository _repository;
  final NotificationService _notificationService;

  EmergencyLockService({
    required HybridAccountRepository repository,
    required NotificationService notificationService,
  })  : _repository = repository,
        _notificationService = notificationService;

  Future<Result<void>> lockAllUserAccounts(String userId) async {
    try {
      // قفل المستخدم نفسه يمنع الدخول للنظام بالكامل
      await _repository.updateUserStatus(userId, true);
      
      await _notificationService.sendLocalNotification(
        title: 'EMERGENCY LOCK ACTIVATED',
        body: 'All system access has been disabled for security reasons.',
        channelId: 'security_channel',
      );
      
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  Future<Result<void>> lockSpecificCard(String cardId) async {
    try {
      await _repository.updateCardStatus(cardId, 'frozen');
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }
}
