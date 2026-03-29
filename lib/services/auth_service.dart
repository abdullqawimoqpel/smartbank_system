import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:uuid/uuid.dart';
import '../core/error/result.dart';
import '../core/utils/encryption.dart';
import '../domain/entities/user.dart';
import '../domain/entities/currency.dart';
import '../domain/entities/bank_account.dart';
import '../domain/entities/savings_account.dart';
import '../domain/entities/account_entity.dart';
import '../data/repositories/hybrid_account_repository.dart';
import '../data/datasources/local/user_local_datasource.dart';

/// خدمة إدارة المصادقة (تسجيل الدخول، التسجيل، الخروج، إلخ)
class AuthService {
  final firebase.FirebaseAuth _firebaseAuth;
  final HybridAccountRepository _repository;
  final UserLocalDataSource _userLocal;
  User? _currentUser;

  AuthService({
    firebase.FirebaseAuth? firebaseAuth,
    required HybridAccountRepository repository,
    required UserLocalDataSource userLocal,
  })  : _firebaseAuth = firebaseAuth ?? firebase.FirebaseAuth.instance,
        _repository = repository,
        _userLocal = userLocal;

  User? get currentUser => _currentUser;

  /// تيار لمتابعة حالة المصادقة (تسجيل الدخول/الخروج)
  Stream<User?> get authStateChanges {
    return _firebaseAuth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        _currentUser = null;
        return null;
      }
      final result = await _repository.getUserByUsername(firebaseUser.email ?? '');
      if (result is Success<User?>) {
        _currentUser = result.data;
        return _currentUser;
      }
      return null;
    });
  }

  /// تسجيل الدخول بالبريد وكلمة المرور
  Future<Result<User>> signInWithEmail(String email, String password) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final firebaseUser = userCredential.user;
      if (firebaseUser == null) return const Failure('Authentication failed');

      final result = await _repository.getUserByUsername(email);
      if (result is Success<User?> && result.data != null) {
        _currentUser = result.data;
        await _userLocal.updateLastLogin(_currentUser!.id);
        return Success(_currentUser!);
      }
      return const Failure('User not found in local database');
    } on firebase.FirebaseAuthException catch (e) {
      return Failure(_mapFirebaseError(e.code));
    } catch (e) {
      return Failure(e.toString());
    }
  }

  /// إنشاء حساب جديد
  Future<Result<User>> signUp({
    required String username,
    required String email,
    required String password,
    required String fullName,
    required Currency currency,
    int initialBalance = 0,
    bool isSavings = false,
    double? interestRate,
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final firebaseUser = userCredential.user;
      if (firebaseUser == null) return const Failure('Failed to create user');

      final salt = EncryptionService.generateSalt();
      final passwordHash = EncryptionService.hashPassword(password, salt);

      final accountId = const Uuid().v4();
      final now = DateTime.now();

      AccountEntity account;
      if (isSavings) {
        account = SavingsAccount(
          id: accountId,
          ownerName: fullName,
          currency: currency,
          createdAt: now,
          balance: initialBalance,
          interestRate: interestRate ?? 0.0,
        );
      } else {
        account = BankAccount(
          id: accountId,
          ownerName: fullName,
          currency: currency,
          createdAt: now,
          balance: initialBalance,
        );
      }

      final user = User(
        id: const Uuid().v4(),
        username: username,
        passwordHash: passwordHash,
        passwordSalt: salt,
        email: email,
        accounts: [account],
        createdAt: now,
      );

      await _repository.saveUser(user);
      final encryptionKey = EncryptionService.generateSalt();
      await EncryptionService.storeEncryptionKey(user.id, encryptionKey);

      _currentUser = user;
      return Success(user);
    } on firebase.FirebaseAuthException catch (e) {
      return Failure(_mapFirebaseError(e.code));
    } catch (e) {
      return Failure(e.toString());
    }
  }

  /// تسجيل الخروج
  Future<Result<void>> signOut() async {
    try {
      await _firebaseAuth.signOut();
      _currentUser = null;
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  /// إعادة تعيين كلمة المرور
  Future<Result<void>> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  /// تغيير كلمة المرور
  Future<Result<void>> changePassword(String currentPassword, String newPassword) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return const Failure('No user logged in');
      final credential = firebase.EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
      if (_currentUser != null) {
        final newSalt = EncryptionService.generateSalt();
        final newHash = EncryptionService.hashPassword(newPassword, newSalt);
        final updatedUser = _currentUser!.copyWith(
          passwordHash: newHash,
          passwordSalt: newSalt,
        );
        await _repository.saveUser(updatedUser);
        _currentUser = updatedUser;
      }
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  /// حذف الحساب
  Future<Result<void>> deleteAccount() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return const Failure('No user logged in');
      if (_currentUser != null) {
        await _userLocal.deleteUser(_currentUser!.id);
      }
      await user.delete();
      _currentUser = null;
      return const Success(null);
    } catch (e) {
      return Failure(e.toString());
    }
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Wrong password';
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-disabled':
        return 'This user has been disabled';
      default:
        return 'Authentication failed: $code';
    }
  }
}
