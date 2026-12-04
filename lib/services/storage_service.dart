import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

/// Service untuk mengelola upload/download file ke Firebase Storage
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload file foto presensi
  /// Path format: attendance_photos/{sessionId}/{uid}/{checkin|checkout}.jpg
  Future<String> uploadAttendancePhoto({
    required String sessionId,
    required String uid,
    required Uint8List photoBytes,
    required bool isCheckIn,
  }) async {
    try {
      final fileName = isCheckIn ? 'checkin.jpg' : 'checkout.jpg';
      final path = 'attendance_photos/$sessionId/$uid/$fileName';
      
      final ref = _storage.ref().child(path);
      
      // Upload dengan metadata
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'sessionId': sessionId,
          'uid': uid,
          'type': isCheckIn ? 'checkin' : 'checkout',
          'uploadedAt': DateTime.now().toIso8601String(),
        },
      );

      final uploadTask = ref.putData(photoBytes, metadata);
      final snapshot = await uploadTask;
      
      // Return download URL
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Gagal upload foto: ${e.toString()}');
    }
  }

  /// Mendapatkan download URL foto
  Future<String> getPhotoDownloadUrl(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Gagal mendapatkan URL foto: ${e.toString()}');
    }
  }

  /// Hapus foto presensi
  Future<void> deleteAttendancePhoto({
    required String sessionId,
    required String uid,
    required bool isCheckIn,
  }) async {
    try {
      final fileName = isCheckIn ? 'checkin.jpg' : 'checkout.jpg';
      final path = 'attendance_photos/$sessionId/$uid/$fileName';
      await _storage.ref().child(path).delete();
    } catch (e) {
      // Ignore error jika file tidak ditemukan
          debugPrint('Gagal hapus foto (mungkin sudah tidak ada): ${e.toString()}');
    }
  }

  /// Hapus semua foto peserta di satu sesi
  Future<void> deleteAllSessionPhotos(String sessionId, String uid) async {
    try {
      final folderRef = _storage.ref().child('attendance_photos/$sessionId/$uid');
      final listResult = await folderRef.listAll();
      
      for (final item in listResult.items) {
        await item.delete();
      }
    } catch (e) {
          debugPrint('Gagal hapus semua foto: ${e.toString()}');
    }
  }
}