import 'package:cloud_firestore/cloud_firestore.dart';

class BusinessModel {
  String id;
  String name; // Project Name (e.g., Rickshaw 1)
  double investedAmount; // Initial Capital
  double totalProfitGiven; // Total profit returned so far
  DateTime startDate;
  bool isActive; // True = Running, False = Closed

  BusinessModel({
    required this.id,
    required this.name,
    required this.investedAmount,
    required this.totalProfitGiven,
    required this.startDate,
    this.isActive = true,
  });

  factory BusinessModel.fromMap(Map<String, dynamic> map, String docId) {
    return BusinessModel(
      id: docId,
      name: map['name'] ?? '',
      investedAmount: (map['investedAmount'] ?? 0).toDouble(),
      totalProfitGiven: (map['totalProfitGiven'] ?? 0).toDouble(),
      startDate: (map['startDate'] as Timestamp).toDate(),
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'investedAmount': investedAmount,
      'totalProfitGiven': totalProfitGiven,
      'startDate': startDate,
      'isActive': isActive,
    };
  }
}
