import 'package:flutter/material.dart';
import '../models/business_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'transaction_provider.dart'; // Balance update korar jonno lagbe

class BusinessProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<BusinessModel> _businesses = [];
  List<BusinessModel> get businesses => _businesses;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // 1. Fetch Projects
  Future<void> fetchBusinesses() async {
    try {
      QuerySnapshot snapshot = await _db
          .collection('businesses')
          .orderBy('startDate', descending: true)
          .get();

      _businesses = snapshot.docs
          .map(
            (doc) => BusinessModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();

      notifyListeners();
    } catch (e) {
      print("Error fetching businesses: $e");
    }
  }

  // 2. Start New Investment (Create Project)
  Future<void> startNewInvestment({
    required String name,
    required double amount,
    required DateTime date,
    required TransactionProvider transProvider, // Balance komate hobe
  }) async {
    _isLoading = true;
    notifyListeners();

    WriteBatch batch = _db.batch();

    // A. Create Business Record
    DocumentReference businessRef = _db.collection('businesses').doc();
    batch.set(businessRef, {
      'name': name,
      'investedAmount': amount,
      'totalProfitGiven': 0.0,
      'startDate': date,
      'isActive': true,
    });

    // B. Add Transaction (Expense: Investment)
    DocumentReference transRef = _db.collection('transactions').doc();
    batch.set(transRef, {
      'id': transRef.id,
      'amount': amount,
      'type': 'investment', // Balance kombe
      'description': 'Invested in: $name',
      'date': date,
      'memberName': 'Business Account',
    });

    await batch.commit();

    // UI Update
    await fetchBusinesses();
    await transProvider.fetchDashboardData();

    _isLoading = false;
    notifyListeners();
  }

  // 3. Add Profit Return from Project
  Future<void> addProfitReturn({
    required String businessId,
    required String businessName,
    required double amount,
    required DateTime date,
    required TransactionProvider transProvider,
  }) async {
    _isLoading = true;
    notifyListeners();

    WriteBatch batch = _db.batch();

    // A. Update Business (Increase Profit Count)
    DocumentReference businessRef = _db
        .collection('businesses')
        .doc(businessId);
    batch.update(businessRef, {
      'totalProfitGiven': FieldValue.increment(amount),
    });

    // B. Add Transaction (Income: Profit Return)
    DocumentReference transRef = _db.collection('transactions').doc();
    batch.set(transRef, {
      'id': transRef.id,
      'amount': amount,
      'type': 'profit_return', // Balance barbe
      'description': 'Profit from: $businessName',
      'date': date,
      'memberName': 'Business Account',
    });

    await batch.commit();
    await fetchBusinesses();
    await transProvider.fetchDashboardData();

    _isLoading = false;
    notifyListeners();
  }

  // 4. Close Project (Return Capital to Main Fund)
  // 4. Close Project (Return Specific Capital Amount) - UPDATED
  Future<void> closeProject({
    required BusinessModel business,
    required double returnAmount, // NEW: User ja bolbe, tai ferot ashbe
    required TransactionProvider transProvider,
  }) async {
    _isLoading = true;
    notifyListeners();

    WriteBatch batch = _db.batch();

    // A. Mark Business as Inactive
    DocumentReference businessRef = _db
        .collection('businesses')
        .doc(business.id);
    batch.update(businessRef, {'isActive': false});

    // B. Return Capital to Main Fund (Income)
    // Jodi returnAmount 0 hoy (purotai loss), tahole transaction add hobe na, naki 0 dekhabo?
    // Record rakha valo.
    DocumentReference transRef = _db.collection('transactions').doc();
    batch.set(transRef, {
      'id': transRef.id,
      'amount': returnAmount, // User input amount
      'type': 'capital_return', // Balance barbe
      'description': 'Capital Return (Closed: ${business.name})',
      'date': DateTime.now(),
      'memberName': 'Business Account',
    });

    await batch.commit();
    await fetchBusinesses();
    await transProvider.fetchDashboardData();

    _isLoading = false;
    notifyListeners();
  }
}
