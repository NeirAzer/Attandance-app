import 'package:cloud_firestore/cloud_firestore.dart';

/// Model untuk record presensi peserta (Attendance Record)
/// Satu peserta hanya boleh memiliki satu record per sesi
/// Document ID format: {sessionId}_{uid}
class AttendanceRecordModel {
  final String id;
  final String sessionId;
  final String participantUid;
  final String participantName;
  final Timestamp? checkInAt;
  final String? checkInStatus; // 'on_time', 'late'
  final String? checkInPhotoPath;
  final Timestamp? checkOutAt;
  final String? checkOutStatus; // 'not_yet', 'on_time', 'late', 'completed'
  final String? checkOutPhotoPath;
  final Timestamp createdAt;
  final Timestamp updatedAt;

  AttendanceRecordModel({
    required this.id,
    required this.sessionId,
    required this.participantUid,
    required this.participantName,
    this.checkInAt,
    this.checkInStatus,
    this.checkInPhotoPath,
    this.checkOutAt,
    this.checkOutStatus,
    this.checkOutPhotoPath,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Factory constructor dari DocumentSnapshot
  factory AttendanceRecordModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AttendanceRecordModel(
      id: doc.id,
      sessionId: data['sessionId'] ?? '',
      participantUid: data['participantUid'] ?? '',
      participantName: data['participantName'] ?? '',
      checkInAt: data['checkInAt'],
      checkInStatus: data['checkInStatus'],
      checkInPhotoPath: data['checkInPhotoPath'],
      checkOutAt: data['checkOutAt'],
      checkOutStatus: data['checkOutStatus'] ?? 'not_yet',
      checkOutPhotoPath: data['checkOutPhotoPath'],
      createdAt: data['createdAt'] ?? Timestamp.now(),
      updatedAt: data['updatedAt'] ?? Timestamp.now(),
    );
  }

  /// Konversi ke Map untuk Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'sessionId': sessionId,
      'participantUid': participantUid,
      'participantName': participantName,
      'checkInAt': checkInAt,
      'checkInStatus': checkInStatus,
      'checkInPhotoPath': checkInPhotoPath,
      'checkOutAt': checkOutAt,
      'checkOutStatus': checkOutStatus,
      'checkOutPhotoPath': checkOutPhotoPath,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  /// Copy dengan field yang diubah
  AttendanceRecordModel copyWith({
    Timestamp? checkInAt,
    String? checkInStatus,
    String? checkInPhotoPath,
    Timestamp? checkOutAt,
    String? checkOutStatus,
    String? checkOutPhotoPath,
    Timestamp? updatedAt,
  }) {
    return AttendanceRecordModel(
      id: id,
      sessionId: sessionId,
      participantUid: participantUid,
      participantName: participantName,
      checkInAt: checkInAt ?? this.checkInAt,
      checkInStatus: checkInStatus ?? this.checkInStatus,
      checkInPhotoPath: checkInPhotoPath ?? this.checkInPhotoPath,
      checkOutAt: checkOutAt ?? this.checkOutAt,
      checkOutStatus: checkOutStatus ?? this.checkOutStatus,
      checkOutPhotoPath: checkOutPhotoPath ?? this.checkOutPhotoPath,
      createdAt: createdAt,
      updatedAt: updatedAt ?? Timestamp.now(),
    );
  }

  /// Cek apakah sudah check-in
  bool get hasCheckedIn => checkInAt != null;

  /// Cek apakah sudah check-out
  bool get hasCheckedOut => checkOutAt != null;

  /// Cek apakah check-in tepat waktu
  bool get isCheckInOnTime => checkInStatus == 'on_time';

  /// Cek apakah check-in terlambat
  bool get isCheckInLate => checkInStatus == 'late';

  /// Cek apakah belum check-out (status not_yet)
  bool get isNotCheckedOut => checkOutStatus == 'not_yet';

  /// Mendapatkan status display untuk UI
  String get displayStatus {
    if (!hasCheckedIn) return 'Belum Check-in';
    if (!hasCheckedOut) return 'Sudah Check-in, Belum Check-out';
    return 'Selesai';
  }

  /// Mendapatkan label status check-in
  String get checkInStatusLabel {
    if (!hasCheckedIn) return '-';
    return checkInStatus == 'on_time' ? 'Tepat Waktu' : 'Terlambat';
  }

  /// Mendapatkan label status check-out
  String get checkOutStatusLabel {
    if (!hasCheckedOut) return '-';
    switch (checkOutStatus) {
      case 'on_time':
        return 'Tepat Waktu';
      case 'late':
        return 'Terlambat';
      case 'completed':
        return 'Selesai';
      default:
        return checkOutStatus ?? '-';
    }
  }

  @override
  String toString() {
    return 'AttendanceRecordModel(id: $id, sessionId: $sessionId, participantUid: $participantUid, checkIn: $checkInAt, checkOut: $checkOutAt)';
  }
}