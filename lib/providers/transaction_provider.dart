import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<TransactionModel> _transactions = [];
  List<TransactionModel> get transactions => _transactions;

  double _totalBalance = 0;
  double get totalBalance => _totalBalance;

  // *** NEW: Variables for Dashboard UI ***
  double _totalIncome = 0;
  double get totalIncome => _totalIncome;

  double _totalExpense = 0;
  double get totalExpense => _totalExpense;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // ==========================================
  // 1. Taka Joma Neya (Savings OR Loan Return)
  // ==========================================
  Future<void> addDeposit({
    required String memberId,
    required String memberName,
    required double amount,
    required double fine,
    required String month,
    required String year,
    required String type,
    required DateTime date,
  }) async {
    _isLoading = true;
    notifyListeners();

    WriteBatch batch = _db.batch();

    // A. Transaction Entry
    DocumentReference transRef = _db.collection('transactions').doc();
    batch.set(transRef, {
      'id': transRef.id,
      'memberId': memberId,
      'memberName': memberName,
      'amount': amount,
      'type': type,
      'description': type == 'deposit'
          ? 'Monthly Savings ($month $year)'
          : 'Loan Repayment ($month $year)',
      'date': date,
    });

    // B. Fine Entry
    if (fine > 0 && type == 'deposit') {
      DocumentReference fineRef = _db.collection('transactions').doc();
      batch.set(fineRef, {
        'id': fineRef.id,
        'memberId': memberId,
        'memberName': memberName,
        'amount': fine,
        'type': 'fine',
        'description': 'Late Fee ($month $year)',
        'date': date,
      });
    }

    // C. Savings Update
    if (type == 'deposit') {
      DocumentReference memberRef = _db.collection('members').doc(memberId);
      batch.update(memberRef, {'totalDeposit': FieldValue.increment(amount)});
    }

    // D. Loan Update (Jodi Loan Return hoy)
    if (type == 'loan_return') {
      QuerySnapshot loanSnapshot = await _db
          .collection('loans')
          .where('memberId', isEqualTo: memberId)
          .where('isApproved', isEqualTo: true)
          .where('isFullyPaid', isEqualTo: false)
          .get();

      if (loanSnapshot.docs.isNotEmpty) {
        DocumentReference loanRef = loanSnapshot.docs.first.reference;
        batch.update(loanRef, {'paidAmount': FieldValue.increment(amount)});
      }
    }

    await batch.commit();
    await fetchDashboardData();

    _isLoading = false;
    notifyListeners();
  }

  // ==========================================
  // 2. Khoroch Entry (Operational OR Project)
  // ==========================================
  Future<void> addExpense({
    required String description,
    required double amount,
    required String type, // 'expense_op' or 'expense_project'
    String? businessId, // Optional
    String? businessName, // Optional
  }) async {
    _isLoading = true;
    notifyListeners();

    await _db.collection('transactions').add({
      'amount': amount,
      'type': type,
      'description': description,
      'date': DateTime.now(),
      'memberName': businessName ?? 'Office Expense',
      'businessId': businessId,
    });

    await fetchDashboardData();

    _isLoading = false;
    notifyListeners();
  }

  // ==========================================
  // 3. Business Investment & Profit Return
  // ==========================================
  Future<void> addBusinessTransaction({
    required String description,
    required double amount,
    required String type,
  }) async {
    _isLoading = true;
    notifyListeners();

    await _db.collection('transactions').add({
      'amount': amount,
      'type': type,
      'description': description,
      'date': DateTime.now(),
      'memberName': 'Business Account',
    });

    await fetchDashboardData();
    _isLoading = false;
    notifyListeners();
  }

  // ==========================================
  // 4. Check Duplicate Savings
  // ==========================================
  Future<bool> checkDuplicateSavings(
    String memberId,
    String month,
    String year,
  ) async {
    try {
      final QuerySnapshot result = await _db
          .collection('transactions')
          .where('memberId', isEqualTo: memberId)
          .where('type', isEqualTo: 'deposit')
          .get();

      for (var doc in result.docs) {
        String desc = doc['description'];
        if (desc.contains(month) && desc.contains(year)) {
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // ==========================================
  // 5. Dashboard Data Load (UPDATED FOR BENTO GRID)
  // ==========================================
  // ==========================================
  // 5. Dashboard Data Load (Custom Logic: Balance = Savings)
  // ==========================================
  Future<void> fetchDashboardData() async {
    try {
      // 1. Calculate Total Balance directly from 'members' collection
      // (This ensures only CURRENT members' savings are counted)
      QuerySnapshot memberSnapshot = await _db.collection('members').get();

      double currentMemberSavings = 0;

      for (var doc in memberSnapshot.docs) {
        // যাদের অ্যাকাউন্ট ক্লোজ (inactive), তাদের totalDeposit আগেই ০ করা হয়েছে।
        // তাই এখানে শুধু Active মেম্বারদের টাকাই যোগ হবে।
        double deposit = (doc['totalDeposit'] ?? 0).toDouble();
        currentMemberSavings += deposit;
      }

      // 2. Calculate Income & Expense from 'transactions' collection
      QuerySnapshot transSnapshot = await _db
          .collection('transactions')
          .orderBy('date', descending: true)
          .get();

      _transactions = transSnapshot.docs
          .map(
            (doc) => TransactionModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();

      double projectProfit = 0;
      double actualExpenses = 0;

      for (var trans in _transactions) {
        // Income = Only Project Profits
        if (trans.type == 'profit_return') {
          projectProfit += trans.amount;
        }

        // Expense = Office Cost + Project Cost
        if (trans.type == 'expense_op' || trans.type == 'expense_project') {
          actualExpenses += trans.amount;
        }
      }

      // 3. Set Final Values
      _totalBalance = currentMemberSavings; // এখন এটা শুধুই মেম্বারদের সেভিংস
      _totalIncome = projectProfit;
      _totalExpense = actualExpenses;

      notifyListeners();
    } catch (e) {
      print("Error fetching dashboard data: $e");
    }
  }
}
