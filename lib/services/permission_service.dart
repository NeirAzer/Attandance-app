import 'package:permission_handler/permission_handler.dart';

/// Service untuk mengelola izin perangkat (kamera, storage)
class PermissionService {
  /// Meminta izin kamera
  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Meminta izin storage (untuk Android < 13)
  Future<bool> requestStoragePermission() async {
    final status = await Permission.storage.request();
    return status.isGranted;
  }

  /// Meminta izin photos (untuk Android 13+ / iOS)
  Future<bool> requestPhotosPermission() async {
    final status = await Permission.photos.request();
    return status.isGranted;
  }

  /// Meminta semua izin yang diperlukan untuk presensi
  Future<bool> requestAttendancePermissions() async {
    final cameraGranted = await requestCameraPermission();
    
    // Cek versi Android untuk menentukan izin storage yang tepat
    // Permission.storage untuk Android < 13, Permission.photos untuk Android 13+
    final storageGranted = await requestStoragePermission();
    final photosGranted = await requestPhotosPermission();
    
    return cameraGranted && (storageGranted || photosGranted);
  }

  /// Cek status izin kamera
  Future<bool> isCameraPermissionGranted() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  /// Cek status izin storage
  Future<bool> isStoragePermissionGranted() async {
    final storageStatus = await Permission.storage.status;
    final photosStatus = await Permission.photos.status;
    return storageStatus.isGranted || photosStatus.isGranted;
  }

  /// Buka pengaturan aplikasi jika izin ditolak permanen
  Future<void> openAppSettings() async {
    await openAppSettings();
  }
}