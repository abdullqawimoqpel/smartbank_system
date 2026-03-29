/// مصدر البيانات البعيد باستخدام Firebase Firestore.
/// يوفر دوال منخفضة المستوى للتعامل مع Firestore،
/// مع معالجة التشفير للبيانات الحساسة (البطاقات).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Note: We hide Transaction from cloud_firestore to avoid conflict with our domain Entity
import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import '../../../core/utils/encryption.dart';
import '../../../core/utils/logger.dart';

class FirebaseRemoteDataSource {
  final FirebaseFirestore _firestore;

  FirebaseRemoteDataSource({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // ===================== Users =====================

  /// جلب بيانات مستخدم باسم المستخدم (معرف وبيانات).
  Future<Map<String, dynamic>?> getUserByUsername(String username) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('username', isEqualTo: username)
          .limit(1)
          .get();
      if (snapshot.docs.isEmpty) return null;
      final doc = snapshot.docs.first;
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    } catch (e, s) {
      AppLogger.e('Error getting user by username from Firebase', error: e, stackTrace: s);
      return null;
    }
  }

  /// حفظ بيانات مستخدم (إدراج أو تحديث).
  Future<void> saveUser(Map<String, dynamic> userData) async {
    try {
      final docRef = _firestore.collection('users').doc(userData['id']);
      await docRef.set(userData);
    } catch (e, s) {
      AppLogger.e('Error saving user to Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// تحديث جزئي لبيانات مستخدم.
  Future<void> updateUser(String userId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('users').doc(userId).update(updates);
    } catch (e, s) {
      AppLogger.e('Error updating user in Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// حذف مستخدم.
  Future<void> deleteUser(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).delete();
    } catch (e, s) {
      AppLogger.e('Error deleting user from Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// جلب جميع المستخدمين (للمسؤول).
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, s) {
      AppLogger.e('Error getting all users from Firebase', error: e, stackTrace: s);
      return [];
    }
  }

  // ===================== Accounts =====================

  /// جلب بيانات حساب بواسطة المعرف.
  Future<Map<String, dynamic>?> getAccountById(String accountId) async {
    try {
      final doc = await _firestore.collection('accounts').doc(accountId).get();
      if (!doc.exists) return null;
      final data = doc.data()!;
      data['id'] = doc.id;
      return data;
    } catch (e, s) {
      AppLogger.e('Error getting account from Firebase', error: e, stackTrace: s);
      return null;
    }
  }

  /// جلب جميع حسابات مستخدم معين.
  Future<List<Map<String, dynamic>>> getAccountsByUserId(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('accounts')
          .where('userId', isEqualTo: userId)
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, s) {
      AppLogger.e('Error getting accounts by user from Firebase', error: e, stackTrace: s);
      return [];
    }
  }

  /// حفظ حساب جديد.
  Future<void> saveAccount(Map<String, dynamic> accountData) async {
    try {
      await _firestore.collection('accounts').doc(accountData['id']).set(accountData);
    } catch (e, s) {
      AppLogger.e('Error saving account to Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// تحديث رصيد حساب فقط (أسرع).
  Future<void> updateAccountBalance(String accountId, int newBalance) async {
    try {
      await _firestore.collection('accounts').doc(accountId).update({
        'balance': newBalance,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e, s) {
      AppLogger.e('Error updating account balance in Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// حذف حساب.
  Future<void> deleteAccount(String accountId) async {
    try {
      await _firestore.collection('accounts').doc(accountId).delete();
    } catch (e, s) {
      AppLogger.e('Error deleting account from Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  // ===================== Transactions =====================

  /// حفظ معاملة جديدة (إدراج).
  Future<void> saveTransaction(Map<String, dynamic> transactionData) async {
    try {
      await _firestore.collection('transactions').add(transactionData);
    } catch (e, s) {
      AppLogger.e('Error saving transaction to Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// جلب معاملات حساب معين (مرتبة تنازلياً حسب الوقت).
  Future<List<Map<String, dynamic>>> getTransactionsByAccountId(
    String accountId, {
    int limit = 50,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('transactions')
          .where('accountId', isEqualTo: accountId)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, s) {
      AppLogger.e('Error getting transactions from Firebase', error: e, stackTrace: s);
      return [];
    }
  }

  /// جلب جميع المعاملات في النظام (للمسؤول).
  Future<List<Map<String, dynamic>>> getAllTransactions({int limit = 50}) async {
    try {
      final snapshot = await _firestore
          .collection('transactions')
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, s) {
      AppLogger.e('Error getting all transactions from Firebase', error: e, stackTrace: s);
      return [];
    }
  }

  // ===================== Virtual Cards =====================

  /// حفظ بطاقة افتراضية (بعد تشفير البيانات الحساسة).
  Future<void> saveVirtualCard(Map<String, dynamic> cardData) async {
    try {
      // تشفير البيانات الحساسة قبل التخزين
      final accountId = cardData['accountId'];
      final encryptionKey = await EncryptionService.getEncryptionKey(accountId);
      if (encryptionKey == null) {
        throw Exception('Encryption key not found for account $accountId');
      }
      final encryptedCard = {
        ...cardData,
        'cardNumber': EncryptionService.encryptStatic(cardData['cardNumber'], encryptionKey),
        'cvv': EncryptionService.encryptStatic(cardData['cvv'], encryptionKey),
        'pin': EncryptionService.encryptStatic(cardData['pin'], encryptionKey),
      };
      await _firestore.collection('virtual_cards').doc(cardData['id']).set(encryptedCard);
    } catch (e, s) {
      AppLogger.e('Error saving virtual card to Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// جلب بطاقة افتراضية بواسطة المعرف (مع فك التشفير).
  Future<Map<String, dynamic>?> getVirtualCardById(String cardId) async {
    try {
      final doc = await _firestore.collection('virtual_cards').doc(cardId).get();
      if (!doc.exists) return null;
      final data = doc.data()!;
      final accountId = data['accountId'];
      final encryptionKey = await EncryptionService.getEncryptionKey(accountId);
      if (encryptionKey == null) {
        throw Exception('Encryption key not found for account $accountId');
      }
      return {
        ...data,
        'cardNumber': EncryptionService.decryptStatic(data['cardNumber'], encryptionKey),
        'cvv': EncryptionService.decryptStatic(data['cvv'], encryptionKey),
        'pin': EncryptionService.decryptStatic(data['pin'], encryptionKey),
        'id': doc.id,
      };
    } catch (e, s) {
      AppLogger.e('Error getting virtual card from Firebase', error: e, stackTrace: s);
      return null;
    }
  }

  /// جلب جميع بطاقات حساب معين (مع فك التشفير).
  Future<List<Map<String, dynamic>>> getVirtualCardsByAccountId(String accountId) async {
    try {
      final snapshot = await _firestore
          .collection('virtual_cards')
          .where('accountId', isEqualTo: accountId)
          .get();
      final encryptionKey = await EncryptionService.getEncryptionKey(accountId);
      if (encryptionKey == null) {
        throw Exception('Encryption key not found for account $accountId');
      }
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          ...data,
          'cardNumber': EncryptionService.decryptStatic(data['cardNumber'], encryptionKey),
          'cvv': EncryptionService.decryptStatic(data['cvv'], encryptionKey),
          'pin': EncryptionService.decryptStatic(data['pin'], encryptionKey),
          'id': doc.id,
        };
      }).toList();
    } catch (e, s) {
      AppLogger.e('Error getting virtual cards from Firebase', error: e, stackTrace: s);
      return [];
    }
  }

  /// تحديث حالة البطاقة (تجميد/تفعيل).
  Future<void> updateCardStatus(String cardId, String status) async {
    try {
      await _firestore.collection('virtual_cards').doc(cardId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e, s) {
      AppLogger.e('Error updating card status in Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// تحديث PIN البطاقة (يتم استقبال PIN مشفر).
  Future<void> updateCardPin(String cardId, String encryptedPin) async {
    try {
      await _firestore.collection('virtual_cards').doc(cardId).update({
        'pin': encryptedPin,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e, s) {
      AppLogger.e('Error updating card PIN in Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  // ===================== Beneficiaries =====================

  /// جلب قائمة المستفيدين لمستخدم معين.
  Future<List<Map<String, dynamic>>> getBeneficiariesByUserId(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('beneficiaries')
          .where('userId', isEqualTo: userId)
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, s) {
      AppLogger.e('Error getting beneficiaries from Firebase', error: e, stackTrace: s);
      return [];
    }
  }

  /// إضافة مستفيد.
  Future<void> addBeneficiary(Map<String, dynamic> beneficiaryData) async {
    try {
      await _firestore.collection('beneficiaries').add(beneficiaryData);
    } catch (e, s) {
      AppLogger.e('Error adding beneficiary to Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// حذف مستفيد (باستخدام userId و targetUserId).
  Future<void> removeBeneficiary(String userId, String targetUserId) async {
    try {
      final snapshot = await _firestore
          .collection('beneficiaries')
          .where('userId', isEqualTo: userId)
          .where('targetUserId', isEqualTo: targetUserId)
          .get();
      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e, s) {
      AppLogger.e('Error removing beneficiary from Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  // ===================== Audit Logs =====================

  /// حفظ سجل تدقيق.
  Future<void> saveAuditLog(Map<String, dynamic> logData) async {
    try {
      await _firestore.collection('audit_logs').add(logData);
    } catch (e, s) {
      AppLogger.e('Error saving audit log to Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// جلب سجلات التدقيق (آخر limit).
  Future<List<Map<String, dynamic>>> getAuditLogs({int limit = 100}) async {
    try {
      final snapshot = await _firestore
          .collection('audit_logs')
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, s) {
      AppLogger.e('Error getting audit logs from Firebase', error: e, stackTrace: s);
      return [];
    }
  }

  // ===================== Fraud Alerts =====================

  /// حفظ تنبيه احتيال.
  Future<void> saveFraudAlert(Map<String, dynamic> alertData) async {
    try {
      await _firestore.collection('fraud_alerts').add(alertData);
    } catch (e, s) {
      AppLogger.e('Error saving fraud alert to Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// جلب تنبيهات الاحتيال (آخر limit).
  Future<List<Map<String, dynamic>>> getFraudAlerts({int limit = 100}) async {
    try {
      final snapshot = await _firestore
          .collection('fraud_alerts')
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, s) {
      AppLogger.e('Error getting fraud alerts from Firebase', error: e, stackTrace: s);
      return [];
    }
  }

  /// وضع علامة على التنبيه كمُحلّ.
  Future<void> resolveFraudAlert(String alertId) async {
    try {
      await _firestore.collection('fraud_alerts').doc(alertId).update({
        'isResolved': true,
        'resolvedAt': FieldValue.serverTimestamp(),
      });
    } catch (e, s) {
      AppLogger.e('Error resolving fraud alert in Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  // ===================== KYC =====================

  Future<void> saveKYCDocument(Map<String, dynamic> docData) async {
    try {
      await _firestore.collection('kyc_documents').doc(docData['id']).set(docData);
    } catch (e, s) {
      AppLogger.e('Error saving KYC document in Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getKYCDocument(String docId) async {
    try {
      final doc = await _firestore.collection('kyc_documents').doc(docId).get();
      if (!doc.exists) return null;
      final data = doc.data()!;
      data['id'] = doc.id;
      return data;
    } catch (e, s) {
      AppLogger.e('Error getting KYC document from Firebase', error: e, stackTrace: s);
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getKYCSubmissions({DateTime? start, DateTime? end}) async {
    try {
      Query query = _firestore.collection('kyc_documents');
      if (start != null) {
        query = query.where('submittedAt', isGreaterThanOrEqualTo: start.toIso8601String());
      }
      if (end != null) {
        query = query.where('submittedAt', isLessThanOrEqualTo: end.toIso8601String());
      }
      final snapshot = await query.get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, s) {
      AppLogger.e('Error getting KYC submissions from Firebase', error: e, stackTrace: s);
      return [];
    }
  }

  // ===================== AML =====================

  Future<void> saveAMLReport(Map<String, dynamic> reportData) async {
    try {
      await _firestore.collection('aml_reports').add(reportData);
    } catch (e, s) {
      AppLogger.e('Error saving AML report in Firebase', error: e, stackTrace: s);
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getAMLReportsByUserId(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('aml_reports')
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, s) {
      AppLogger.e('Error getting AML reports from Firebase', error: e, stackTrace: s);
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getAllAMLReports({DateTime? start, DateTime? end}) async {
    try {
      Query query = _firestore.collection('aml_reports').orderBy('timestamp', descending: true);
      if (start != null) {
        query = query.where('timestamp', isGreaterThanOrEqualTo: start.toIso8601String());
      }
      if (end != null) {
        query = query.where('timestamp', isLessThanOrEqualTo: end.toIso8601String());
      }
      final snapshot = await query.get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, s) {
      AppLogger.e('Error getting all AML reports from Firebase', error: e, stackTrace: s);
      return [];
    }
  }

  // ===================== Real-time Streams =====================

  /// الاستماع للتغييرات في حساب معين.
  Stream<DocumentSnapshot> watchAccount(String accountId) {
    return _firestore.collection('accounts').doc(accountId).snapshots();
  }

  /// الاستماع للمعاملات الجديدة لحساب معين.
  Stream<QuerySnapshot> watchTransactions(String accountId) {
    return _firestore
        .collection('transactions')
        .where('accountId', isEqualTo: accountId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}
