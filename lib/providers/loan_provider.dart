import '../models/loan_model.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoanProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<LoanModel> _loans = [];
  List<LoanModel> get loans => _loans;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // *** CALCULATIONS (Logic Restored) ***

  // 1. Total Active Loans Amount
  double get totalActiveLoanAmount {
    double total = 0;
    for (var loan in _loans) {
      if (loan.isApproved && !loan.isFullyPaid && !loan.isRejected) {
        total += (loan.principalAmount - loan.paidAmount);
      }
    }
    return total;
  }

  // 2. Total Pending Requests
  int get pendingRequestCount {
    return _loans.where((l) => !l.isApproved && !l.isRejected).length;
  }

  // ==========================
  // 1. FETCH LOANS
  // ==========================
  Future<void> fetchLoans() async {
    _isLoading = true;
    try {
      QuerySnapshot snapshot = await _db
          .collection('loans')
          .orderBy('requestDate', descending: true)
          .get();

      _loans = snapshot.docs
          .map(
            (doc) =>
                LoanModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      print("Error fetching loans: $e");
      notifyListeners();
    }
  }

  // ==========================
  // 2. ADD LOAN REQUEST (Updated: No Interest Rate)
  // ==========================
  Future<void> addLoanRequest({
    required String memberId,
    required String memberName,
    required double amount,
    required String duration,
    required String reason,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      DocumentReference docRef = _db.collection('loans').doc();

      LoanModel newLoan = LoanModel(
        id: docRef.id,
        memberId: memberId,
        memberName: memberName,
        principalAmount: amount,
        // Interest Rate removed here
        requestDate: DateTime.now(),
        paidAmount: 0,
        isApproved: false,
        isRejected: false,
        isFullyPaid: false,
      );

      await docRef.set(newLoan.toMap());
      await fetchLoans();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // ==========================
  // 3. APPROVE LOAN
  // ==========================
  Future<void> approveLoan(String loanId) async {
    try {
      // 1. Get Loan Details
      DocumentSnapshot loanDoc = await _db
          .collection('loans')
          .doc(loanId)
          .get();
      if (!loanDoc.exists) return;

      double amount = (loanDoc['principalAmount'] ?? 0).toDouble();
      String memberId = loanDoc['memberId'];
      String memberName = loanDoc['memberName'];

      WriteBatch batch = _db.batch();

      // 2. Update Loan Status
      DocumentReference loanRef = _db.collection('loans').doc(loanId);
      batch.update(loanRef, {
        'isApproved': true,
        'status': 'active',
        'approvalDate': DateTime.now(),
        'isRejected': false,
      });

      // 3. Create Transaction Record
      DocumentReference transRef = _db.collection('transactions').doc();
      batch.set(transRef, {
        'id': transRef.id,
        'memberId': memberId,
        'memberName': memberName,
        'amount': amount,
        'type': 'loan_given',
        'description': 'Loan Disbursed to $memberName',
        'date': DateTime.now(),
      });

      await batch.commit();
      await fetchLoans();
    } catch (e) {
      print("Error approving loan: $e");
      rethrow;
    }
  }

  // ==========================
  // 4. REJECT LOAN
  // ==========================
  Future<void> rejectLoan(String loanId) async {
    try {
      await _db.collection('loans').doc(loanId).update({
        'isRejected': true,
        'status': 'rejected',
        'isApproved': false,
      });
      await fetchLoans();
    } catch (e) {
      print("Error rejecting loan: $e");
      rethrow;
    }
  }

  // ==========================
  // 5. UPDATE PAYMENT
  // ==========================
  Future<void> updateLoanPayment(String loanId, double amountPaid) async {
    DocumentReference loanRef = _db.collection('loans').doc(loanId);

    DocumentSnapshot doc = await loanRef.get();
    double currentPaid = (doc['paidAmount'] ?? 0).toDouble();
    double principal = (doc['principalAmount'] ?? 0).toDouble();

    double newPaid = currentPaid + amountPaid;
    bool isFullyPaid = newPaid >= principal;

    await loanRef.update({
      'paidAmount': newPaid,
      'isFullyPaid': isFullyPaid,
      'status': isFullyPaid ? 'paid' : 'active',
    });

    await fetchLoans();
  }
}
