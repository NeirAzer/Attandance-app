import 'package:cloud_firestore/cloud_firestore.dart';

/// Model untuk data pengguna (User)
/// Menggunakan UID dari Firebase Authentication sebagai document ID
class UserModel {
  final String uid;
  final String displayName;
  final String email;
  final String? phone;
  final String role; // 'participant' atau 'admin'
  final Timestamp createdAt;
  final Timestamp updatedAt;

  UserModel({
    required this.uid,
    required this.displayName,
    required this.email,
    this.phone,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Factory constructor untuk membuat UserModel dari DocumentSnapshot Firestore
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      displayName: data['displayName'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'],
      role: data['role'] ?? 'participant',
      createdAt: data['createdAt'] ?? Timestamp.now(),
      updatedAt: data['updatedAt'] ?? Timestamp.now(),
    );
  }

  /// Konversi ke Map untuk disimpan ke Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'displayName': displayName,
      'email': email,
      'phone': phone,
      'role': role,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  /// Copy dengan field yang diubah
  UserModel copyWith({
    String? displayName,
    String? email,
    String? phone,
    String? role,
    Timestamp? updatedAt,
  }) {
    return UserModel(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      createdAt: createdAt,
      updatedAt: updatedAt ?? Timestamp.now(),
    );
  }

  /// Cek apakah user adalah admin
  bool get isAdmin => role == 'admin';

  /// Cek apakah user adalah participant
  bool get isParticipant => role == 'participant';

  @override
  String toString() {
    return 'UserModel(uid: $uid, displayName: $displayName, email: $email, role: $role)';
  }
}