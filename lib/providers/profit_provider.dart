import '../models/member_model.dart';
import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfitProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  double _netProfit = 0;
  double get netProfit => _netProfit;

  double _totalEligibleMemberDeposit =
      0; // Total deposit of ELIGIBLE members only
  double get totalEligibleMemberDeposit => _totalEligibleMemberDeposit;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // List to keep track of who is getting profit in this session
  List<MemberModel> _eligibleMembers = [];
  List<MemberModel> get eligibleMembers => _eligibleMembers;

  // 1. Calculate Profit with Date Filter (FINAL LOGIC)
  Future<void> calculateProfit({required DateTime cutoffDate}) async {
    _isLoading = true;
    notifyListeners();

    try {
      // A. Get All Members
      QuerySnapshot memberSnapshot = await _db.collection('members').get();
      List<MemberModel> allMembers = memberSnapshot.docs
          .map(
            (doc) =>
                MemberModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();

      // B. Filter Members (Checking Joining Date)
      _eligibleMembers = [];
      double sumDeposits = 0;

      for (var member in allMembers) {
        // Logic: Jodi member er joining date CUTOFF date er pore hoy,
        // tahole se ei profit pabe na.
        // Emonki tar jodi deposit thakeo, se pabe na karon se late e ashche.
        if (member.joiningDate.isAfter(cutoffDate)) {
          continue; // Skip Sayem (New Member)
        }

        if (member.totalDeposit > 0) {
          _eligibleMembers.add(member);
          sumDeposits += member.totalDeposit;
        }
      }
      _totalEligibleMemberDeposit = sumDeposits;

      // C. Calculate Net Profit (Income - Distributed)
      QuerySnapshot transSnapshot = await _db.collection('transactions').get();
      List<TransactionModel> transactions = transSnapshot.docs
          .map(
            (doc) => TransactionModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();

      double totalProfitGenerated = 0;
      double totalProjectExpenses = 0;
      double totalProfitAlreadyDistributed = 0;

      for (var trans in transactions) {
        if (trans.type == 'profit_return') {
          totalProfitGenerated += trans.amount;
        }
        if (trans.type == 'expense_project') {
          totalProjectExpenses += trans.amount;
        }
        if (trans.type == 'profit_share_distributed') {
          totalProfitAlreadyDistributed += trans.amount;
        }
      }

      _netProfit =
          (totalProfitGenerated - totalProjectExpenses) -
          totalProfitAlreadyDistributed;
      if (_netProfit < 0) _netProfit = 0;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print("Error calculating profit: $e");
      _isLoading = false;
      notifyListeners();
    }
  }

  // 2. Distribute Profit (Only to Eligible Members)
  Future<void> distributeProfit() async {
    if (_netProfit <= 0 || _totalEligibleMemberDeposit <= 0) return;

    _isLoading = true;
    notifyListeners();

    WriteBatch batch = _db.batch();

    try {
      // Use the _eligibleMembers list (Filtered list)
      for (var member in _eligibleMembers) {
        // Ratio based on ELIGIBLE total deposit
        double sharePercentage =
            member.totalDeposit / _totalEligibleMemberDeposit;
        double memberShare = sharePercentage * _netProfit;

        if (memberShare > 0) {
          // A. Balance Update
          DocumentReference memberRef = _db
              .collection('members')
              .doc(member.id);
          batch.update(memberRef, {
            'totalDeposit': FieldValue.increment(memberShare),
          });

          // B. Transaction Record
          DocumentReference transRef = _db.collection('transactions').doc();
          batch.set(transRef, {
            'id': transRef.id,
            'memberId': member.id,
            'memberName': member.name,
            'amount': memberShare,
            'type': 'profit_share_distributed',
            'description': 'Profit Share Received',
            'date': DateTime.now(),
          });
        }
      }

      await batch.commit();

      // Reset after distribution
      _netProfit = 0;
      _eligibleMembers = [];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      throw e;
    }
  }
}
