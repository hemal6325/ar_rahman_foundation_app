import 'package:cloud_firestore/cloud_firestore.dart';

class LoanModel {
  String id;
  String memberId;
  String memberName;
  double principalAmount;
  double paidAmount;
  bool isApproved;
  bool isRejected; // NEW: Rejected kina bujhar jonno
  bool isFullyPaid;
  DateTime requestDate;

  LoanModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.principalAmount,
    required this.paidAmount,
    this.isApproved = false,
    this.isRejected = false, // Default false
    this.isFullyPaid = false,
    required this.requestDate,
  });

  factory LoanModel.fromMap(Map<String, dynamic> map, String docId) {
    return LoanModel(
      id: docId,
      memberId: map['memberId'] ?? '',
      memberName: map['memberName'] ?? '',
      principalAmount: (map['principalAmount'] ?? 0).toDouble(),
      paidAmount: (map['paidAmount'] ?? 0).toDouble(),
      isApproved: map['isApproved'] ?? false,
      isRejected: map['isRejected'] ?? false, // Load from DB
      isFullyPaid: map['isFullyPaid'] ?? false,
      requestDate: (map['requestDate'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'memberId': memberId,
      'memberName': memberName,
      'principalAmount': principalAmount,
      'paidAmount': paidAmount,
      'isApproved': isApproved,
      'isRejected': isRejected, // Save to DB
      'isFullyPaid': isFullyPaid,
      'requestDate': requestDate,
    };
  }
}
