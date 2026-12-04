import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_session_model.dart';
import '../models/attendance_record_model.dart';

/// Service untuk operasi CRUD ke Cloud Firestore
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== SESSION OPERATIONS ====================

  /// Collection reference untuk attendance_sessions
  CollectionReference get _sessionsCollection => _firestore.collection('attendance_sessions');

  /// Collection reference untuk attendance_records
  CollectionReference get _recordsCollection => _firestore.collection('attendance_records');

  /// Stream daftar sesi (real-time)
  /// Bisa difilter berdasarkan status
  Stream<List<AttendanceSessionModel>> getSessionsStream({String? status}) {
    Query query = _sessionsCollection.orderBy('createdAt', descending: true);
    
    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => AttendanceSessionModel.fromFirestore(doc)).toList();
    });
  }

  /// Stream sesi yang visible ke participant (published & not cancelled)
  Stream<List<AttendanceSessionModel>> getPublishedSessionsStream() {
    return _sessionsCollection
        .where('status', isEqualTo: 'published')
        .orderBy('checkInOpensAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => AttendanceSessionModel.fromFirestore(doc))
          .where((session) => !session.isCancelled)
          .toList();
    });
  }

  /// Mendapatkan sesi by ID (one-time fetch)
  Future<AttendanceSessionModel?> getSessionById(String sessionId) async {
    try {
      final doc = await _sessionsCollection.doc(sessionId).get();
      if (doc.exists) {
        return AttendanceSessionModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Gagal mengambil sesi: ${e.toString()}');
    }
  }

      /// Membuat sesi baru (Admin only) - dari AttendanceSessionModel
  Future<String> createSession(AttendanceSessionModel session) async {
    try {
      final docRef = await _sessionsCollection.add(session.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Gagal membuat sesi: ${e.toString()}');
    }
  }

      /// Membuat sesi baru (Admin only) - dari Map data
      Future<String> createSessionFromMap(Map<String, dynamic> sessionData) async {
        try {
          final docRef = await _sessionsCollection.add(sessionData);
          return docRef.id;
        } catch (e) {
          throw Exception('Gagal membuat sesi: ${e.toString()}');
        }
      }

  /// Update sesi (Admin only)
  Future<void> updateSession(String sessionId, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = Timestamp.now();
      await _sessionsCollection.doc(sessionId).update(data);
    } catch (e) {
      throw Exception('Gagal update sesi: ${e.toString()}');
    }
  }

  /// Hapus sesi (Admin only)
  Future<void> deleteSession(String sessionId) async {
    try {
      await _sessionsCollection.doc(sessionId).delete();
    } catch (e) {
      throw Exception('Gagal hapus sesi: ${e.toString()}');
    }
  }

  // ==================== ATTENDANCE RECORD OPERATIONS ====================

  /// Mendapatkan record presensi by sessionId dan participantUid
  Future<AttendanceRecordModel?> getAttendanceRecord(String sessionId, String participantUid) async {
    try {
      final docId = '${sessionId}_$participantUid';
      final doc = await _recordsCollection.doc(docId).get();
      if (doc.exists) {
        return AttendanceRecordModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Gagal mengambil record presensi: ${e.toString()}');
    }
  }

  /// Stream record presensi untuk satu peserta (real-time)
  Stream<AttendanceRecordModel?> getAttendanceRecordStream(String sessionId, String participantUid) {
    final docId = '${sessionId}_$participantUid';
    return _recordsCollection.doc(docId).snapshots().map((doc) {
      if (doc.exists) {
        return AttendanceRecordModel.fromFirestore(doc);
      }
      return null;
    });
  }

  /// Stream semua record presensi untuk satu sesi (Admin monitoring)
  Stream<List<AttendanceRecordModel>> getSessionAttendanceRecordsStream(String sessionId) {
    return _recordsCollection
        .where('sessionId', isEqualTo: sessionId)
        .orderBy('checkInAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => AttendanceRecordModel.fromFirestore(doc)).toList();
    });
  }

  /// Stream riwayat presensi untuk satu peserta (Participant history)
  Stream<List<AttendanceRecordModel>> getParticipantAttendanceHistoryStream(String participantUid) {
    return _recordsCollection
        .where('participantUid', isEqualTo: participantUid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => AttendanceRecordModel.fromFirestore(doc)).toList();
    });
  }

  /// Membuat record check-in baru
  Future<void> createCheckInRecord({
    required String sessionId,
    required String participantUid,
    required String participantName,
    required String checkInStatus,
    required String checkInPhotoPath,
  }) async {
    try {
      final docId = '${sessionId}_$participantUid';
      final record = AttendanceRecordModel(
        id: docId,
        sessionId: sessionId,
        participantUid: participantUid,
        participantName: participantName,
        checkInAt: Timestamp.now(),
        checkInStatus: checkInStatus,
        checkInPhotoPath: checkInPhotoPath,
        checkOutStatus: 'not_yet',
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      );

      await _recordsCollection.doc(docId).set(record.toFirestore());
    } catch (e) {
      throw Exception('Gagal membuat record check-in: ${e.toString()}');
    }
  }

  /// Update record untuk check-out
  Future<void> updateCheckOutRecord({
    required String sessionId,
    required String participantUid,
    required String checkOutStatus,
    required String checkOutPhotoPath,
  }) async {
    try {
      final docId = '${sessionId}_$participantUid';
      await _recordsCollection.doc(docId).update({
        'checkOutAt': Timestamp.now(),
        'checkOutStatus': checkOutStatus,
        'checkOutPhotoPath': checkOutPhotoPath,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Gagal update record check-out: ${e.toString()}');
    }
  }

  /// Cek apakah peserta sudah check-in di sesi ini
  Future<bool> hasCheckedIn(String sessionId, String participantUid) async {
    final record = await getAttendanceRecord(sessionId, participantUid);
    return record?.hasCheckedIn ?? false;
  }

  /// Cek apakah peserta sudah check-out di sesi ini
  Future<bool> hasCheckedOut(String sessionId, String participantUid) async {
    final record = await getAttendanceRecord(sessionId, participantUid);
    return record?.hasCheckedOut ?? false;
  }
}