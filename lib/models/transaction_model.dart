import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  String id;
  String? memberId; // Kar jonno transaction (optional for office expense)
  String memberName; // Showing name easily
  double amount;
  String
  type; // 'deposit', 'fine', 'joining_fee', 'expense_project', 'expense_op', 'loan_given', 'loan_return', 'profit_income'
  String description;
  DateTime date;

  TransactionModel({
    required this.id,
    this.memberId,
    required this.memberName,
    required this.amount,
    required this.type,
    required this.description,
    required this.date,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map, String docId) {
    return TransactionModel(
      id: docId,
      memberId: map['memberId'],
      memberName: map['memberName'] ?? 'N/A',
      amount: (map['amount'] ?? 0).toDouble(),
      type: map['type'] ?? '',
      description: map['description'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'memberId': memberId,
      'memberName': memberName,
      'amount': amount,
      'type': type, // Eita diye filter hobe
      'description': description,
      'date': date,
    };
  }
}
