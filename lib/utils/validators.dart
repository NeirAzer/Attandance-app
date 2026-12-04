/// Validator untuk form input
class Validators {
  /// Validasi email
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email tidak boleh kosong';
    }
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Format email tidak valid';
    }
    
    return null;
  }

  /// Validasi password
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password tidak boleh kosong';
    }
    
    if (value.length < 6) {
      return 'Password minimal 6 karakter';
    }
    
    return null;
  }

  /// Validasi konfirmasi password
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password tidak boleh kosong';
    }
    
    if (value != password) {
      return 'Password tidak cocok';
    }
    
    return null;
  }

  /// Validasi nama lengkap
  static String? validateDisplayName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nama lengkap tidak boleh kosong';
    }
    
    if (value.trim().length < 2) {
      return 'Nama minimal 2 karakter';
    }
    
    if (value.trim().length > 50) {
      return 'Nama maksimal 50 karakter';
    }
    
    return null;
  }

  /// Validasi nomor telepon (opsional)
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Opsional
    }
    
    // Hapus karakter non-digit
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    
    if (digitsOnly.length < 10 || digitsOnly.length > 13) {
      return 'Nomor telepon tidak valid (10-13 digit)';
    }
    
    return null;
  }

  /// Validasi field required (tidak boleh kosong)
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName tidak boleh kosong';
    }
    return null;
  }

  /// Validasi panjang minimal
  static String? validateMinLength(String? value, int minLength, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName tidak boleh kosong';
    }
    
    if (value.trim().length < minLength) {
      return '$fieldName minimal $minLength karakter';
    }
    
    return null;
  }

  /// Validasi panjang maksimal
  static String? validateMaxLength(String? value, int maxLength, String fieldName) {
    if (value != null && value.trim().length > maxLength) {
      return '$fieldName maksimal $maxLength karakter';
    }
    
    return null;
  }

  /// Validasi judul sesi
  static String? validateSessionTitle(String? value) {
    return validateMinLength(value, 3, 'Judul sesi');
  }

  /// Validasi deskripsi sesi
  static String? validateSessionDescription(String? value) {
    return validateMaxLength(value, 500, 'Deskripsi');
  }

  /// Validasi lokasi
  static String? validateLocation(String? value) {
    return validateMinLength(value, 3, 'Lokasi');
  }

  /// Validasi jadwal sesi (pastikan urutan waktu benar)
  static Map<String, String?> validateSessionSchedule({
    required DateTime startAt,
    required DateTime endAt,
    required DateTime checkInOpensAt,
    required DateTime checkInOnTimeUntil,
    required DateTime checkInClosesAt,
    required DateTime checkOutOpensAt,
    required DateTime checkOutDueAt,
    required DateTime checkOutClosesAt,
  }) {
    final errors = <String, String?>{};

    // Check-in opens harus sebelum atau sama dengan check-in on time until
    if (checkInOpensAt.isAfter(checkInOnTimeUntil)) {
      errors['checkInOpensAt'] = 'Check-in dibuka harus sebelum batas tepat waktu';
    }

    // Check-in on time until harus sebelum atau sama dengan check-in closes
    if (checkInOnTimeUntil.isAfter(checkInClosesAt)) {
      errors['checkInOnTimeUntil'] = 'Batas tepat waktu harus sebelum check-in ditutup';
    }

    // Check-in closes harus sebelum atau sama dengan startAt
    if (checkInClosesAt.isAfter(startAt)) {
      errors['checkInClosesAt'] = 'Check-in ditutup harus sebelum atau sama dengan waktu mulai';
    }

    // StartAt harus sebelum endAt
    if (startAt.isAfter(endAt)) {
      errors['startAt'] = 'Waktu mulai harus sebelum waktu selesai';
    }

    // Check-out opens harus setelah atau sama dengan startAt
    if (checkOutOpensAt.isBefore(startAt)) {
      errors['checkOutOpensAt'] = 'Check-out dibuka harus setelah waktu mulai';
    }

    // Check-out due harus sebelum atau sama dengan check-out closes
    if (checkOutDueAt.isAfter(checkOutClosesAt)) {
      errors['checkOutDueAt'] = 'Batas check-out harus sebelum check-out ditutup';
    }

    // Check-out closes harus sebelum atau sama dengan endAt
    if (checkOutClosesAt.isAfter(endAt)) {
      errors['checkOutClosesAt'] = 'Check-out ditutup harus sebelum atau sama dengan waktu selesai';
    }

    return errors;
  }
}