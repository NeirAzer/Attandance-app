import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Helper untuk format tanggal dan waktu
class DateHelper {
  // Formatters
  static final DateFormat _dateFormat = DateFormat('dd MMMM yyyy', 'id_ID');
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMMM yyyy HH:mm', 'id_ID');
  static final DateFormat _fullDateTimeFormat = DateFormat('EEEE, dd MMMM yyyy HH:mm', 'id_ID');
  static final DateFormat _dayMonthFormat = DateFormat('dd MMM', 'id_ID');
  static final DateFormat _timeOnlyFormat = DateFormat('HH:mm:ss');

  /// Format Timestamp ke string tanggal (dd MMMM yyyy)
  static String formatDate(Timestamp timestamp) {
    return _dateFormat.format(timestamp.toDate());
  }

  /// Format Timestamp ke string waktu (HH:mm)
  static String formatTime(Timestamp timestamp) {
    return _timeFormat.format(timestamp.toDate());
  }

  /// Format Timestamp ke string tanggal dan waktu (dd MMMM yyyy HH:mm)
  static String formatDateTime(Timestamp timestamp) {
    return _dateTimeFormat.format(timestamp.toDate());
  }

  /// Format Timestamp ke string lengkap (EEEE, dd MMMM yyyy HH:mm)
  static String formatFullDateTime(Timestamp timestamp) {
    return _fullDateTimeFormat.format(timestamp.toDate());
  }

  /// Format Timestamp ke hari dan bulan (dd MMM)
  static String formatDayMonth(Timestamp timestamp) {
    return _dayMonthFormat.format(timestamp.toDate());
  }

  /// Format Timestamp ke waktu saja (HH:mm:ss)
  static String formatTimeOnly(Timestamp timestamp) {
    return _timeOnlyFormat.format(timestamp.toDate());
  }

  /// Format DateTime ke string tanggal
  static String formatDateFromDateTime(DateTime dateTime) {
    return _dateFormat.format(dateTime);
  }

  /// Format DateTime ke string waktu
  static String formatTimeFromDateTime(DateTime dateTime) {
    return _timeFormat.format(dateTime);
  }

  /// Format DateTime ke string tanggal dan waktu
  static String formatDateTimeFromDateTime(DateTime dateTime) {
    return _dateTimeFormat.format(dateTime);
  }

  /// Mendapatkan Timestamp sekarang
  static Timestamp now() {
    return Timestamp.now();
  }

  /// Membuat Timestamp dari DateTime
  static Timestamp fromDateTime(DateTime dateTime) {
    return Timestamp.fromDate(dateTime);
  }

  /// Membandingkan dua Timestamp
  /// Return: -1 jika a < b, 0 jika sama, 1 jika a > b
  static int compare(Timestamp a, Timestamp b) {
    return a.compareTo(b);
  }

  /// Cek apakah timestamp a sebelum timestamp b
  static bool isBefore(Timestamp a, Timestamp b) {
    return a.compareTo(b) < 0;
  }

  /// Cek apakah timestamp a setelah timestamp b
  static bool isAfter(Timestamp a, Timestamp b) {
    return a.compareTo(b) > 0;
  }

  /// Cek apakah timestamp sekarang berada di antara start dan end
  static bool isBetween(Timestamp now, Timestamp start, Timestamp end) {
    return now.compareTo(start) >= 0 && now.compareTo(end) <= 0;
  }

  /// Mendapatkan selisih waktu dalam menit
  static int differenceInMinutes(Timestamp start, Timestamp end) {
    return end.toDate().difference(start.toDate()).inMinutes;
  }

  /// Mendapatkan selisih waktu dalam jam
  static int differenceInHours(Timestamp start, Timestamp end) {
    return end.toDate().difference(start.toDate()).inHours;
  }

  /// Parse string ke DateTime (format: yyyy-MM-dd HH:mm)
  static DateTime? parseDateTime(String dateTimeString) {
    try {
      return DateFormat('yyyy-MM-dd HH:mm').parse(dateTimeString);
    } catch (e) {
      return null;
    }
  }

  /// Parse string ke DateTime (format: yyyy-MM-dd)
  static DateTime? parseDate(String dateString) {
    try {
      return DateFormat('yyyy-MM-dd').parse(dateString);
    } catch (e) {
      return null;
    }
  }

  /// Parse string ke DateTime (format: HH:mm)
  static DateTime? parseTime(String timeString) {
    try {
      return DateFormat('HH:mm').parse(timeString);
    } catch (e) {
      return null;
    }
  }

  /// Gabungkan tanggal dan waktu ke Timestamp
  static Timestamp combineDateTime(DateTime date, DateTime time) {
    final combined = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    return Timestamp.fromDate(combined);
  }
}