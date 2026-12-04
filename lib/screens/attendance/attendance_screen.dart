import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../../../services/auth_service.dart';
import '../../../services/firestore_service.dart';
import '../../../services/storage_service.dart';
import '../../../services/permission_service.dart';
import '../../../models/attendance_session_model.dart';
import '../../../utils/date_helper.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/attendance_status_badge.dart';

/// Screen untuk check-in dan check-out presensi
class AttendanceScreen extends StatefulWidget {
  final AttendanceSessionModel session;
  final bool isCheckIn; // true untuk check-in, false untuk check-out

  const AttendanceScreen({
    super.key,
    required this.session,
    required this.isCheckIn,
  });

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  final PermissionService _permissionService = PermissionService();

  Uint8List? _capturedImage;
  bool _isLoading = false;
  bool _isProcessing = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final timeStatus = widget.session.getTimeStatus();

    // Cek apakah bisa melakukan check-in/out
    final canProceed = widget.isCheckIn
        ? widget.session.isCheckInOpen
        : widget.session.isCheckOutOpen;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isCheckIn ? 'Check-in' : 'Check-out'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Session Info
            Card(
              elevation: 0,
              color: colorScheme.primaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            widget.isCheckIn ? Icons.login : Icons.logout,
                            color: colorScheme.onPrimary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.isCheckIn ? 'Check-in Presensi' : 'Check-out Presensi',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                              ),
                              Text(
                                widget.session.title,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AttendanceOverallStatusBadge(
                      checkInStatus: null,
                      checkOutStatus: null,
                      hasCheckedIn: false,
                      hasCheckedOut: false,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Status Waktu
            _buildTimeStatusCard(context, timeStatus, canProceed),

            const SizedBox(height: 24),

            // Camera Preview / Capture
            if (_capturedImage == null) ...[
              _buildCameraPlaceholder(context, canProceed),
            ] else ...[
              _buildImagePreview(context),
            ],

            const SizedBox(height: 24),

            // Action Buttons
            if (_capturedImage == null) ...[
              if (canProceed)
                SizedBox(
                  width: double.infinity,
                  child: CustomButton(
                    text: widget.isCheckIn ? 'Ambil Foto Check-in' : 'Ambil Foto Check-out',
                    onPressed: _takePhoto,
                    isLoading: _isLoading,
                    size: ButtonSize.large,
                    icon: Icons.camera_alt,
                  ),
                )
              else
                _buildDisabledButton(context),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Ulangi',
                      onPressed: _isProcessing ? null : _retakePhoto,
                      variant: ButtonVariant.outline,
                      icon: Icons.refresh,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: widget.isCheckIn ? 'Konfirmasi Check-in' : 'Konfirmasi Check-out',
                      onPressed: _isProcessing ? null : _confirmAttendance,
                      isLoading: _isProcessing,
                      icon: Icons.check,
                    ),
                  ),
                ],
              ),
            ],

            // Error Message
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: colorScheme.error, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: colorScheme.error, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Info
            _buildInfoCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeStatusCard(
    BuildContext context,
    String timeStatus,
    bool canProceed,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    String title;
    String subtitle;
    Color color;
    IconData icon;

    if (widget.isCheckIn) {
      if (timeStatus == 'upcoming') {
        title = 'Check-in Belum Dibuka';
        subtitle = 'Check-in dibuka pada ${DateHelper.formatDateTime(widget.session.checkInOpensAt)}';
        color = Colors.blue;
        icon = Icons.schedule;
      } else if (timeStatus == 'checkin_open') {
        final now = DateTime.now();
        final onTimeUntil = widget.session.checkInOnTimeUntil.toDate();
        if (now.isBefore(onTimeUntil) || now.isAtSameMomentAs(onTimeUntil)) {
          title = 'Check-in Tepat Waktu';
          subtitle = 'Batas tepat waktu: ${DateHelper.formatTime(widget.session.checkInOnTimeUntil)}';
          color = Colors.green;
          icon = Icons.check_circle;
        } else {
          title = 'Check-in Terlambat';
          subtitle = 'Batas tepat waktu telah lewat (${DateHelper.formatTime(widget.session.checkInOnTimeUntil)})';
          color = Colors.orange;
          icon = Icons.access_time;
        }
      } else {
        title = 'Check-in Telah Ditutup';
        subtitle = 'Check-in ditutup pada ${DateHelper.formatDateTime(widget.session.checkInClosesAt)}';
        color = Colors.red;
        icon = Icons.block;
      }
    } else {
      if (timeStatus == 'checkin_open' || timeStatus == 'upcoming') {
        title = 'Check-out Belum Dibuka';
        subtitle = 'Check-out dibuka pada ${DateHelper.formatDateTime(widget.session.checkOutOpensAt)}';
        color = Colors.blue;
        icon = Icons.schedule;
      } else if (timeStatus == 'checkout_open') {
        final now = DateTime.now();
        final dueAt = widget.session.checkOutDueAt.toDate();
        if (now.isBefore(dueAt) || now.isAtSameMomentAs(dueAt)) {
          title = 'Check-out Tepat Waktu';
          subtitle = 'Batas check-out: ${DateHelper.formatTime(widget.session.checkOutDueAt)}';
          color = Colors.green;
          icon = Icons.check_circle;
        } else {
          title = 'Check-out Terlambat';
          subtitle = 'Batas check-out telah lewat (${DateHelper.formatTime(widget.session.checkOutDueAt)})';
          color = Colors.orange;
          icon = Icons.access_time;
        }
      } else {
        title = 'Check-out Telah Ditutup';
        subtitle = 'Check-out ditutup pada ${DateHelper.formatDateTime(widget.session.checkOutClosesAt)}';
        color = Colors.red;
        icon = Icons.block;
      }
    }

    return Card(
      elevation: 0,
      color: color.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPlaceholder(BuildContext context, bool canProceed) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      height: 280,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
          width: 2,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.camera_alt_outlined,
            size: 64,
            color: canProceed
                ? colorScheme.primary
                : colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            canProceed
                ? 'Tekan tombol di bawah untuk mengambil foto'
                : 'Foto tidak dapat diambil saat ini',
            style: TextStyle(
              fontSize: 16,
              color: colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Pastikan wajah terlihat jelas dalam frame',
            style: TextStyle(
              fontSize: 13,
              color: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: 280,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            image: DecorationImage(
              image: MemoryImage(_capturedImage!),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Preview Foto',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDisabledButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: CustomButton(
        text: widget.isCheckIn ? 'Check-in Tidak Tersedia' : 'Check-out Tidak Tersedia',
        onPressed: null,
        variant: ButtonVariant.ghost,
        size: ButtonSize.large,
        icon: Icons.block,
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Informasi Penting',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoItem('Foto akan dikompres otomatis sebelum diunggah'),
            _buildInfoItem('Waktu presensi menggunakan waktu server (tidak bisa dimanipulasi)'),
            _buildInfoItem('Foto disimpan aman di Firebase Storage'),
            if (widget.isCheckIn) ...[
              _buildInfoItem('Status terlambat ditentukan oleh batas tepat waktu'),
            ] else ...[
              _buildInfoItem('Harus check-in terlebih dahulu sebelum check-out'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String text) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle,
            size: 16,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _takePhoto() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Request permissions
      final hasPermission = await _permissionService.requestAttendancePermissions();
      if (!hasPermission) {
        throw Exception('Izin kamera dan penyimpanan diperlukan');
      }

      // Capture photo
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 80,
      );

      if (photo != null) {
        final bytes = await photo.readAsBytes();
        
        // Compress image
        final compressedBytes = await FlutterImageCompress.compressWithList(
          bytes,
          quality: 70,
          minWidth: 800,
          minHeight: 600,
        );

        if (mounted) {
          setState(() {
            _capturedImage = compressedBytes;
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal mengambil foto: ${e.toString()}';
      });
    }
  }

  void _retakePhoto() {
    setState(() {
      _capturedImage = null;
      _errorMessage = null;
    });
  }

  Future<void> _confirmAttendance() async {
    if (_capturedImage == null) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final authService = context.read<AuthService>();
      final firestoreService = context.read<FirestoreService>();
      final storageService = context.read<StorageService>();

      final uid = authService.currentUid;
      final userProfile = await authService.getUserProfile(uid!);

      if (userProfile == null) throw Exception('Profil user tidak ditemukan');

      // Upload photo to Firebase Storage
      final photoUrl = await storageService.uploadAttendancePhoto(
        sessionId: widget.session.id,
        uid: uid,
        photoBytes: _capturedImage!,
        isCheckIn: widget.isCheckIn,
      );

      if (widget.isCheckIn) {
        // Determine check-in status
        final now = DateTime.now();
        final onTimeUntil = widget.session.checkInOnTimeUntil.toDate();
        final checkInStatus = now.isAfter(onTimeUntil) ? 'late' : 'on_time';

        // Create check-in record
        await firestoreService.createCheckInRecord(
          sessionId: widget.session.id,
          participantUid: uid,
          participantName: userProfile.displayName,
          checkInStatus: checkInStatus,
          checkInPhotoPath: photoUrl,
        );
      } else {
        // Determine check-out status
        final now = DateTime.now();
        final dueAt = widget.session.checkOutDueAt.toDate();
        final checkOutStatus = now.isAfter(dueAt) ? 'late' : 'on_time';

        // Update check-out record
        await firestoreService.updateCheckOutRecord(
          sessionId: widget.session.id,
          participantUid: uid,
          checkOutStatus: checkOutStatus,
          checkOutPhotoPath: photoUrl,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isCheckIn ? 'Check-in berhasil!' : 'Check-out berhasil!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Kembali ke screen sebelumnya
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _errorMessage = 'Gagal: ${e.toString()}';
      });
    }
  }
}