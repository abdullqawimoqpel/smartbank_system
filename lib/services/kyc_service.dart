import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../data/repositories/hybrid_account_repository.dart';
import 'notification_service.dart';
import '../core/utils/logger.dart';
import '../core/error/result.dart';

import '../domain/entities/kyc_document.dart';

/// خدمة التحقق من الهوية (KYC – Know Your Customer)
class KYCService {
  final HybridAccountRepository _repository;
  final FirebaseStorage _storage;
  final NotificationService _notificationService;

  KYCService({
    required HybridAccountRepository repository,
    required FirebaseStorage storage,
    required NotificationService notificationService,
  })  : _repository = repository,
        _storage = storage,
        _notificationService = notificationService;

  /// رفع مستند للتحقق
  Future<KYCDocument> submitDocument({
    required String userId,
    required KYCDocumentType type,
    required File documentFile,
  }) async {
    if (!_validateDocument(documentFile)) {
      throw Exception('Invalid document');
    }
    final documentUrl = await _uploadDocument(userId, documentFile, type);
    final document = KYCDocument(
      id: const Uuid().v4(),
      userId: userId,
      type: type,
      documentUrl: documentUrl,
      status: KYCStatus.pending,
      submittedAt: DateTime.now(),
    );
    await _saveDocument(document);
    await _notifyAdminNewKYC(userId);
    return document;
  }

  /// التحقق من المستند (للمسؤول)
  Future<bool> verifyIdentity({
    required String userId,
    required String documentId,
    required bool approved,
    String? rejectionReason,
  }) async {
    final document = await _getDocument(documentId);
    if (document == null) return false;
    final updated = document.copyWith(
      status: approved ? KYCStatus.approved : KYCStatus.rejected,
      reviewedAt: DateTime.now(),
      rejectionReason: rejectionReason,
    );
    await _saveDocument(updated);
    if (approved) {
      await _updateUserKYCLevel(userId, KYCLevel.verified);
      await _notificationService.sendLocalNotification(
        title: 'KYC Approved',
        body: 'Your identity verification has been approved',
      );
    } else {
      await _notificationService.sendLocalNotification(
        title: 'KYC Rejected',
        body: 'Your identity verification was rejected: $rejectionReason',
      );
    }
    return true;
  }

  bool _validateDocument(File document) {
    final size = document.lengthSync();
    if (size > 10 * 1024 * 1024) return false;
    final ext = document.path.split('.').last.toLowerCase();
    return ['jpg', 'jpeg', 'png', 'pdf'].contains(ext);
  }

  Future<String> _uploadDocument(String userId, File file, KYCDocumentType type) async {
    final ref = _storage.ref().child('kyc/$userId/${type.name}/${DateTime.now().millisecondsSinceEpoch}');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<void> _saveDocument(KYCDocument doc) async {
    await _repository.saveKYCDocument(doc);
    AppLogger.i('KYC Document saved: ${doc.id}');
  }

  Future<KYCDocument?> _getDocument(String docId) async {
    final result = await _repository.getKYCDocument(docId);
    return result is Success<KYCDocument?> ? result.data : null;
  }

  Future<void> _updateUserKYCLevel(String userId, KYCLevel level) async {
    await _repository.updateUserKYCLevel(userId, level);
  }

  Future<void> _notifyAdminNewKYC(String userId) async {
    AppLogger.i('Admin notified of new KYC submission from user: $userId');
  }
}
