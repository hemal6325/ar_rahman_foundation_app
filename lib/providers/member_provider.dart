import '../models/member_model.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MemberProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<MemberModel> _members = [];
  List<MemberModel> get members => _members;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // 1. Fetch Only Active Members (Fixed Logic for Old Data)
  // 1. Fetch Only Active Members (Fixed for Old Data)
  Future<void> fetchMembers() async {
    _isLoading = true;
    notifyListeners();
    try {
      // A. Fetch ALL members (without .where filter in Firebase)
      QuerySnapshot snapshot = await _db
          .collection('members')
          .orderBy('joiningDate', descending: true)
          .get();

      // B. Convert to List
      var allLoaded = snapshot.docs
          .map(
            (doc) =>
                MemberModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();

      // C. Client-side Filter
      // MemberModel.fromMap logic will default missing status to 'active'
      _members = allLoaded.where((m) => m.status == 'active').toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print("Error fetching members: $e");
    }
  }

  // 2. Fetch Inactive Members (Fixed Logic: Client-side Filter)
  Future<List<MemberModel>> fetchInactiveMembers() async {
    try {
      // A. Fetch ALL members (No .where filter to avoid Index errors)
      QuerySnapshot snapshot = await _db
          .collection('members')
          .orderBy('joiningDate', descending: true)
          .get();

      // B. Convert to List
      var allMembers = snapshot.docs
          .map(
            (doc) =>
                MemberModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();

      // C. Filter locally for 'inactive' status
      // This solves the "No resigned members found" issue
      return allMembers.where((m) => m.status == 'inactive').toList();
    } catch (e) {
      print("Error fetching inactive members: $e");
      return [];
    }
  }

  // 3. Add New Member (Fixed Method Name)
  // 3. ADD NEW MEMBER (Full KYC Update)
  Future<void> addMember({
    required String name,
    required String phone,
    required String email, // New
    required String address,
    required String nid, // New
    required String profession, // New
    required String bloodGroup, // New
    required String referenceId,
    // Nominee Info
    required String nomineeName, // New
    required String nomineeRelation, // New
    required String nomineeAddress, // New
    required String nomineeNid, // New
    required String nomineeProfession, // New
    // Official
    required double joiningFee,
    required DateTime joiningDate,
    String? imagePath, // New (Profile Pic)
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      WriteBatch batch = _db.batch();
      DocumentReference memberRef = _db.collection('members').doc();

      // Creating Full Member Object
      MemberModel newMember = MemberModel(
        id: memberRef.id,
        name: name,
        phone: phone,
        email: email,
        address: address,
        nid: nid,
        profession: profession,
        bloodGroup: bloodGroup,
        referenceId: referenceId,
        joiningDate: joiningDate,
        totalDeposit: 0,
        profileImage: imagePath ?? '', // Saving Local Image Path
        imageUrl: null,
        status: 'active',
        isActive: true,
        // Nominee Data Mapped Correctly
        nomineeName: nomineeName,
        nomineeRelation: nomineeRelation,
        nomineeAddress: nomineeAddress,
        nomineeNid: nomineeNid,
        nomineeProfession: nomineeProfession,
      );

      // 1. Save Member Data
      batch.set(memberRef, newMember.toMap());

      // 2. Save Joining Fee Transaction
      if (joiningFee > 0) {
        DocumentReference transRef = _db.collection('transactions').doc();
        batch.set(transRef, {
          'id': transRef.id,
          'memberId': memberRef.id,
          'memberName': name,
          'amount': joiningFee,
          'type': 'joining_fee',
          'description': 'Admission Fee Received',
          'date': joiningDate,
        });
      }

      await batch.commit();
      await fetchMembers(); // Refresh List

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // 4. Close Account Logic (Updated to Close Loans automatically)
  Future<void> closeMemberAccount({
    required String memberId,
    required String memberName,
    required double netBalance,
  }) async {
    WriteBatch batch = _db.batch();

    // A. Transaction Logic (Refund or Collection)
    String type = netBalance >= 0
        ? 'member_withdrawal'
        : 'loan_settlement_income';
    String desc = netBalance >= 0
        ? 'Account Closed (Refunded)'
        : 'Account Closed (Due Collected)';
    double finalAmount = netBalance.abs();

    if (finalAmount > 0) {
      DocumentReference transRef = _db.collection('transactions').doc();
      batch.set(transRef, {
        'id': transRef.id,
        'memberId': memberId,
        'memberName': memberName,
        'amount': finalAmount,
        'type': type,
        'description': desc,
        'date': DateTime.now(),
      });
    }

    // B. Make Balance Zero & Status Inactive
    DocumentReference memberRef = _db.collection('members').doc(memberId);
    batch.update(memberRef, {'totalDeposit': 0, 'status': 'inactive'});

    // C. *** NEW: CLOSE ACTIVE LOANS AUTOMATICALLY ***
    // Find any open loans for this member and mark them as PAID
    QuerySnapshot loanSnapshot = await _db
        .collection('loans')
        .where('memberId', isEqualTo: memberId)
        .where('isFullyPaid', isEqualTo: false)
        .get();

    for (var doc in loanSnapshot.docs) {
      batch.update(doc.reference, {
        'isFullyPaid': true, // Mark as paid
        'paidAmount': doc['principalAmount'], // Set paid amount = total loan
        'status': 'closed_via_settlement', // Optional flag
      });
    }

    await batch.commit();
    await fetchMembers();
  }

  // 5. Re-activate Member Logic
  Future<void> reactivateMember(String memberId) async {
    await _db.collection('members').doc(memberId).update({
      'status': 'active',
      'joiningDate': DateTime.now(),
    });
    await fetchMembers();
  }
}
