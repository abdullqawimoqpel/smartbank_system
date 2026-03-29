import 'package:cloud_firestore/cloud_firestore.dart';

class Transaction {
  final int id;
  final String accountId;
  final int amount; // positive for deposit, negative for withdraw
  final String type; // 'deposit', 'withdraw', 'transfer'
  final String? categoryId;
  final String? description;
  final double? latitude;
  final double? longitude;
  final String? locationAddress;
  final DateTime timestamp;
  final bool synced;

  Transaction({
    required this.id,
    required this.accountId,
    required this.amount,
    required this.type,
    this.categoryId,
    this.description,
    this.latitude,
    this.longitude,
    this.locationAddress,
    required this.timestamp,
    this.synced = false,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] is String ? int.parse(json['id']) : json['id'],
      accountId: json['accountId'],
      amount: json['amount'],
      type: json['type'],
      categoryId: json['categoryId'],
      description: json['description'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      locationAddress: json['locationAddress'],
      timestamp: json['timestamp'] is String
          ? DateTime.parse(json['timestamp'])
          : (json['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      synced: json['synced'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'accountId': accountId,
      'amount': amount,
      'type': type,
      'categoryId': categoryId,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'locationAddress': locationAddress,
      'timestamp': timestamp.toIso8601String(),
      'synced': synced ? 1 : 0,
    };
  }
}
