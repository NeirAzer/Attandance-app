import 'package:cloud_firestore/cloud_firestore.dart';

/// Model untuk sesi presensi (Attendance Session)
/// Dikelola oleh Admin
class AttendanceSessionModel {
  final String id;
  final String title;
  final String description;
  final String location;
  final Timestamp startAt;
  final Timestamp endAt;
  final Timestamp checkInOpensAt;
  final Timestamp checkInOnTimeUntil;
  final Timestamp checkInClosesAt;
  final Timestamp checkOutOpensAt;
  final Timestamp checkOutDueAt;
  final Timestamp checkOutClosesAt;
  final String status; // 'draft', 'published', 'cancelled', 'completed'
  final String createdBy;
  final Timestamp createdAt;
  final Timestamp updatedAt;

  AttendanceSessionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.startAt,
    required this.endAt,
    required this.checkInOpensAt,
    required this.checkInOnTimeUntil,
    required this.checkInClosesAt,
    required this.checkOutOpensAt,
    required this.checkOutDueAt,
    required this.checkOutClosesAt,
    required this.status,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Factory constructor dari DocumentSnapshot
  factory AttendanceSessionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AttendanceSessionModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      location: data['location'] ?? '',
      startAt: data['startAt'] ?? Timestamp.now(),
      endAt: data['endAt'] ?? Timestamp.now(),
      checkInOpensAt: data['checkInOpensAt'] ?? Timestamp.now(),
      checkInOnTimeUntil: data['checkInOnTimeUntil'] ?? Timestamp.now(),
      checkInClosesAt: data['checkInClosesAt'] ?? Timestamp.now(),
      checkOutOpensAt: data['checkOutOpensAt'] ?? Timestamp.now(),
      checkOutDueAt: data['checkOutDueAt'] ?? Timestamp.now(),
      checkOutClosesAt: data['checkOutClosesAt'] ?? Timestamp.now(),
      status: data['status'] ?? 'draft',
      createdBy: data['createdBy'] ?? '',
      createdAt: data['createdAt'] ?? Timestamp.now(),
      updatedAt: data['updatedAt'] ?? Timestamp.now(),
    );
  }

  /// Konversi ke Map untuk Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'location': location,
      'startAt': startAt,
      'endAt': endAt,
      'checkInOpensAt': checkInOpensAt,
      'checkInOnTimeUntil': checkInOnTimeUntil,
      'checkInClosesAt': checkInClosesAt,
      'checkOutOpensAt': checkOutOpensAt,
      'checkOutDueAt': checkOutDueAt,
      'checkOutClosesAt': checkOutClosesAt,
      'status': status,
      'createdBy': createdBy,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  /// Copy dengan field yang diubah
  AttendanceSessionModel copyWith({
    String? title,
    String? description,
    String? location,
    Timestamp? startAt,
    Timestamp? endAt,
    Timestamp? checkInOpensAt,
    Timestamp? checkInOnTimeUntil,
    Timestamp? checkInClosesAt,
    Timestamp? checkOutOpensAt,
    Timestamp? checkOutDueAt,
    Timestamp? checkOutClosesAt,
    String? status,
    Timestamp? updatedAt,
  }) {
    return AttendanceSessionModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      checkInOpensAt: checkInOpensAt ?? this.checkInOpensAt,
      checkInOnTimeUntil: checkInOnTimeUntil ?? this.checkInOnTimeUntil,
      checkInClosesAt: checkInClosesAt ?? this.checkInClosesAt,
      checkOutOpensAt: checkOutOpensAt ?? this.checkOutOpensAt,
      checkOutDueAt: checkOutDueAt ?? this.checkOutDueAt,
      checkOutClosesAt: checkOutClosesAt ?? this.checkOutClosesAt,
      status: status ?? this.status,
      createdBy: createdBy,
      createdAt: createdAt,
      updatedAt: updatedAt ?? Timestamp.now(),
    );
  }

  /// Cek apakah sesi sudah dipublikasikan
  bool get isPublished => status == 'published';

  /// Cek apakah sesi dalam status draft
  bool get isDraft => status == 'draft';

  /// Cek apakah sesi dibatalkan
  bool get isCancelled => status == 'cancelled';

  /// Cek apakah sesi sudah selesai
  bool get isCompleted => status == 'completed';

  /// Cek apakah sesi bisa dilihat peserta (published dan tidak cancelled)
  bool get isVisibleToParticipant => isPublished && !isCancelled;

  /// Mendapatkan status waktu sesi berdasarkan waktu sekarang
  /// Mengembalikan: 'upcoming', 'checkin_open', 'checkout_open', 'closed'
  String getTimeStatus({Timestamp? currentTime}) {
    final now = currentTime ?? Timestamp.now();
    
    if (now.compareTo(checkInOpensAt) < 0) {
      return 'upcoming';
    } else if (now.compareTo(checkInClosesAt) <= 0) {
      return 'checkin_open';
    } else if (now.compareTo(checkOutClosesAt) <= 0) {
      return 'checkout_open';
    } else {
      return 'closed';
    }
  }

  /// Cek apakah check-in sedang dibuka
  bool get isCheckInOpen {
    final now = Timestamp.now();
    return now.compareTo(checkInOpensAt) >= 0 && now.compareTo(checkInClosesAt) <= 0;
  }

  /// Cek apakah check-out sedang dibuka
  bool get isCheckOutOpen {
    final now = Timestamp.now();
    return now.compareTo(checkOutOpensAt) >= 0 && now.compareTo(checkOutClosesAt) <= 0;
  }

  /// Cek apakah check-in sudah lewat batas tepat waktu (terlambat)
  bool isCheckInLate(Timestamp checkInTime) {
    return checkInTime.compareTo(checkInOnTimeUntil) > 0;
  }

  @override
  String toString() {
    return 'AttendanceSessionModel(id: $id, title: $title, status: $status)';
  }
}