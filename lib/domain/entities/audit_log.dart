enum AuditAction {
  login,
  logout,
  loginFailed,
  createAccount,
  updateAccount,
  deleteAccount,
  deposit,
  withdraw,
  transfer,
  createCard,
  updateCard,
  deleteCard,
  addBeneficiary,
  removeBeneficiary,
  updateUserRole,
  blockUser,
  unblockUser,
  systemSettingChange
}

class AuditLog {
  final String id;
  final DateTime timestamp;
  final String userId;
  final String? adminId;
  final AuditAction action;
  final Map<String, dynamic> details;
  final String ipAddress;
  final String? deviceInfo;

  AuditLog({
    required this.id,
    required this.timestamp,
    required this.userId,
    this.adminId,
    required this.action,
    required this.details,
    required this.ipAddress,
    this.deviceInfo,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toIso8601String(),
    'userId': userId,
    'adminId': adminId,
    'action': action.index,
    'details': details,
    'ipAddress': ipAddress,
    'deviceInfo': deviceInfo,
  };

  factory AuditLog.fromJson(Map<String, dynamic> json) => AuditLog(
    id: json['id'],
    timestamp: DateTime.parse(json['timestamp']),
    userId: json['userId'],
    adminId: json['adminId'],
    action: AuditAction.values[json['action']],
    details: json['details'],
    ipAddress: json['ipAddress'],
    deviceInfo: json['deviceInfo'],
  );
}
