import 'package:cloud_firestore/cloud_firestore.dart';

class MemberModel {
  String id;
  String name;
  String phone;
  String email;
  String address;
  String nid;
  String profession;
  String bloodGroup; // New: Blood Group (e.g., A+, O-)
  String? imageUrl; // New: Member Photo URL (Optional)
  String status;
  String referenceId;
  DateTime joiningDate;
  double totalDeposit;
  String profileImage;

  // Nominee Information
  String nomineeName;
  String nomineeRelation; // New: Relation (e.g., Wife, Brother)
  String nomineeAddress;
  String nomineeNid;
  String nomineeProfession;

  bool isActive;

  MemberModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.nid,
    required this.profession,
    required this.bloodGroup,
    this.imageUrl, // Image initially null hote pare
    required this.nomineeName,
    required this.nomineeRelation,
    required this.nomineeAddress,
    required this.nomineeNid,
    required this.nomineeProfession,
    required this.totalDeposit,
    required this.joiningDate,
    this.isActive = true,
    required this.referenceId,
    required this.profileImage,
    this.status = 'active',
  });

  // Database theke Data anar jonno
  factory MemberModel.fromMap(Map<String, dynamic> map, String docId) {
    return MemberModel(
      id: docId,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      address: map['address'] ?? '',
      nid: map['nid'] ?? '',
      profession: map['profession'] ?? '',
      bloodGroup: map['bloodGroup'] ?? '',
      imageUrl: map['imageUrl'],
      nomineeName: map['nomineeName'] ?? '',
      nomineeRelation: map['nomineeRelation'] ?? '',
      nomineeAddress: map['nomineeAddress'] ?? '',
      nomineeNid: map['nomineeNid'] ?? '',
      nomineeProfession: map['nomineeProfession'] ?? '',
      totalDeposit: (map['totalDeposit'] ?? 0).toDouble(),
      joiningDate: (map['joiningDate'] as Timestamp).toDate(),
      isActive: map['isActive'] ?? true,
      referenceId: map['referenceId'] ?? '',
      profileImage: map['profileImage'] ?? '',
      status: map['status'] ?? 'active',
    );
  }

  // Database e Data pathanor jonno
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'nid': nid,
      'profession': profession,
      'bloodGroup': bloodGroup,
      'imageUrl': imageUrl,
      'nomineeName': nomineeName,
      'nomineeRelation': nomineeRelation,
      'nomineeAddress': nomineeAddress,
      'nomineeNid': nomineeNid,
      'nomineeProfession': nomineeProfession,
      'totalDeposit': totalDeposit,
      'joiningDate': joiningDate,
      'isActive': isActive,
      'referenceId': referenceId,
      'profileImage': profileImage,
      'status': status,
    };
  }
}
