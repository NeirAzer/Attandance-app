import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

/// Service untuk menangani autentikasi dan profil pengguna
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream untuk mendengarkan perubahan status autentikasi
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Mendapatkan user yang sedang login
  User? get currentUser => _auth.currentUser;

  /// Mendapatkan UID user yang sedang login
  String? get currentUid => _auth.currentUser?.uid;

  /// Cek apakah user sedang login
  bool get isLoggedIn => _auth.currentUser != null;

  /// Registrasi user baru dengan email dan password
  /// Otomatis membuat dokumen profil di Firestore dengan role 'participant'
  Future<UserCredential> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
    String? phone,
  }) async {
    try {
      // Buat akun di Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name di Firebase Auth
      await userCredential.user?.updateDisplayName(displayName);

      // Buat dokumen profil di Firestore
      final userModel = UserModel(
        uid: userCredential.user!.uid,
        displayName: displayName,
        email: email,
        phone: phone,
        role: 'participant', // Default role
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      );

      await _firestore.collection('users').doc(userCredential.user!.uid).set(userModel.toFirestore());

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Registrasi gagal: ${e.toString()}');
    }
  }

  /// Login dengan email dan password
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Login gagal: ${e.toString()}');
    }
  }

  /// Logout
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Logout gagal: ${e.toString()}');
    }
  }

  /// Mendapatkan data profil user dari Firestore
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Gagal mengambil profil: ${e.toString()}');
    }
  }

  /// Update profil user (nama dan telepon)
  Future<void> updateUserProfile({
    required String uid,
    String? displayName,
    String? phone,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'updatedAt': Timestamp.now(),
      };

      if (displayName != null && displayName.isNotEmpty) {
        updateData['displayName'] = displayName;
        // Update juga di Firebase Auth
        await _auth.currentUser?.updateDisplayName(displayName);
      }

      if (phone != null) {
        updateData['phone'] = phone;
      }

      await _firestore.collection('users').doc(uid).update(updateData);
    } catch (e) {
      throw Exception('Gagal update profil: ${e.toString()}');
    }
  }

  /// Mendapatkan stream profil user (real-time)
  Stream<UserModel?> getUserProfileStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    });
  }

  /// Menangani error Firebase Auth dan mengembalikan pesan yang user-friendly
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter)';
      case 'email-already-in-use':
        return 'Email sudah terdaftar';
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'user-not-found':
        return 'User tidak ditemukan';
      case 'wrong-password':
        return 'Password salah';
      case 'user-disabled':
        return 'Akun telah dinonaktifkan';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan, coba lagi nanti';
      case 'operation-not-allowed':
        return 'Operasi tidak diizinkan';
      case 'network-request-failed':
        return 'Koneksi jaringan bermasalah';
      default:
        return 'Error: ${e.message}';
    }
  }
}