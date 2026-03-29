import 'account_entity.dart';

enum UserRole { admin, auditor, customer }

class User {
  final String id;
  final String username;
  final String passwordHash;
  final String passwordSalt;
  final String email;
  final String? twoFactorSecret;
  final String? avatarUrl;
  final List<AccountEntity> accounts;
  final UserRole role;
  final bool isBlocked;
  final int failedLoginCount;
  final DateTime? lastLoginAt;
  final DateTime createdAt;

  bool get isAdmin => role == UserRole.admin;
  bool get isAuditor => role == UserRole.auditor;
  bool get isCustomer => role == UserRole.customer;

  User({
    required this.id,
    required this.username,
    required this.passwordHash,
    required this.passwordSalt,
    required this.email,
    this.twoFactorSecret,
    this.avatarUrl,
    required this.accounts,
    this.role = UserRole.customer,
    this.isBlocked = false,
    this.failedLoginCount = 0,
    this.lastLoginAt,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json, {List<AccountEntity>? accounts}) {
    return User(
      id: json['id'],
      username: json['username'],
      passwordHash: json['passwordHash'],
      passwordSalt: json['passwordSalt'] ?? '',
      email: json['email'],
      twoFactorSecret: json['twoFactorSecret'],
      avatarUrl: json['avatarUrl'],
      accounts: accounts ?? [],
      role: UserRole.values[json['role'] ?? 2],
      isBlocked: json['isBlocked'] == 1,
      failedLoginCount: json['failedLoginCount'] ?? 0,
      lastLoginAt: json['lastLoginAt'] != null ? DateTime.parse(json['lastLoginAt']) : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'passwordHash': passwordHash,
      'passwordSalt': passwordSalt,
      'email': email,
      'twoFactorSecret': twoFactorSecret,
      'avatarUrl': avatarUrl,
      'role': role.index,
      'isBlocked': isBlocked ? 1 : 0,
      'failedLoginCount': failedLoginCount,
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  User copyWith({
    String? passwordHash,
    String? passwordSalt,
    String? avatarUrl,
    bool? isBlocked,
    int? failedLoginCount,
    DateTime? lastLoginAt,
    String? twoFactorSecret,
  }) {
    return User(
      id: id,
      username: username,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      email: email,
      twoFactorSecret: twoFactorSecret ?? this.twoFactorSecret,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      accounts: accounts,
      role: role,
      isBlocked: isBlocked ?? this.isBlocked,
      failedLoginCount: failedLoginCount ?? this.failedLoginCount,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      createdAt: createdAt,
    );
  }

  User recordLoginFailure() {
    return copyWith(failedLoginCount: failedLoginCount + 1);
  }

  User recordLoginSuccess() {
    return copyWith(
      failedLoginCount: 0,
      lastLoginAt: DateTime.now(),
    );
  }
}
