import 'package:flutter/material.dart';

/// Badge untuk menampilkan status presensi (check-in/check-out)
class AttendanceStatusBadge extends StatelessWidget {
  final String status; // 'on_time', 'late', 'not_yet', 'completed'
  final bool isCheckIn; // true untuk check-in, false untuk check-out
  final bool showIcon;
  final double fontSize;

  const AttendanceStatusBadge({
    super.key,
    required this.status,
    required this.isCheckIn,
    this.showIcon = true,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getStatusConfig();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: config.backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: config.borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(config.icon, size: fontSize + 2, color: config.textColor),
            const SizedBox(width: 4),
          ],
          Text(
            config.label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: config.textColor,
            ),
          ),
        ],
      ),
    );
  }

  _StatusConfig _getStatusConfig() {
    if (isCheckIn) {
      switch (status) {
        case 'on_time':
          return _StatusConfig(
            label: 'Tepat Waktu',
            backgroundColor: Colors.green.withValues(alpha: 0.1),
            borderColor: Colors.green.withValues(alpha: 0.3),
            textColor: Colors.green,
            icon: Icons.check_circle,
          );
        case 'late':
          return _StatusConfig(
            label: 'Terlambat',
            backgroundColor: Colors.red.withValues(alpha: 0.1),
            borderColor: Colors.red.withValues(alpha: 0.3),
            textColor: Colors.red,
            icon: Icons.access_time_filled,
          );
        default:
          return _StatusConfig(
            label: 'Belum Check-in',
            backgroundColor: Colors.grey.withValues(alpha: 0.1),
            borderColor: Colors.grey.withValues(alpha: 0.3),
            textColor: Colors.grey,
            icon: Icons.radio_button_unchecked,
          );
      }
    } else {
      // Check-out status
      switch (status) {
        case 'on_time':
          return _StatusConfig(
            label: 'Tepat Waktu',
            backgroundColor: Colors.green.withValues(alpha: 0.1),
            borderColor: Colors.green.withValues(alpha: 0.3),
            textColor: Colors.green,
            icon: Icons.check_circle,
          );
        case 'late':
          return _StatusConfig(
            label: 'Terlambat',
            backgroundColor: Colors.orange.withValues(alpha: 0.1),
            borderColor: Colors.orange.withValues(alpha: 0.3),
            textColor: Colors.orange,
            icon: Icons.schedule,
          );
        case 'completed':
          return _StatusConfig(
            label: 'Selesai',
            backgroundColor: Colors.blue.withValues(alpha: 0.1),
            borderColor: Colors.blue.withValues(alpha: 0.3),
            textColor: Colors.blue,
            icon: Icons.done_all,
          );
        case 'not_yet':
        default:
          return _StatusConfig(
            label: 'Belum Check-out',
            backgroundColor: Colors.grey.withValues(alpha: 0.1),
            borderColor: Colors.grey.withValues(alpha: 0.3),
            textColor: Colors.grey,
            icon: Icons.radio_button_unchecked,
          );
      }
    }
  }
}

/// Badge status presensi lengkap (gabungan check-in & check-out)
class AttendanceOverallStatusBadge extends StatelessWidget {
  final String? checkInStatus;
  final String? checkOutStatus;
  final bool hasCheckedIn;
  final bool hasCheckedOut;

  const AttendanceOverallStatusBadge({
    super.key,
    this.checkInStatus,
    this.checkOutStatus,
    required this.hasCheckedIn,
    required this.hasCheckedOut,
  });

  @override
  Widget build(BuildContext context) {
    if (!hasCheckedIn) {
      return _buildBadge(
        'Belum Presensi',
        Colors.grey,
        Icons.radio_button_unchecked,
      );
    }

    if (hasCheckedIn && !hasCheckedOut) {
      final isLate = checkInStatus == 'late';
      return _buildBadge(
        isLate ? 'Check-in Terlambat' : 'Sudah Check-in',
        isLate ? Colors.red : Colors.orange,
        isLate ? Icons.access_time_filled : Icons.login,
      );
    }

    if (hasCheckedIn && hasCheckedOut) {
      final isCheckInLate = checkInStatus == 'late';
      final isCheckOutLate = checkOutStatus == 'late';
      
      if (isCheckInLate || isCheckOutLate) {
        return _buildBadge(
          'Selesai (Terlambat)',
          Colors.red,
          Icons.warning_amber,
        );
      }
      
      return _buildBadge(
        'Hadir Tepat Waktu',
        Colors.green,
        Icons.check_circle,
      );
    }

    return _buildBadge('Unknown', Colors.grey, Icons.help);
  }

  Widget _buildBadge(String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Chip status sederhana untuk list
class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final double fontSize;

  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 1, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusConfig {
  final String label;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final IconData icon;

  _StatusConfig({
    required this.label,
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
    required this.icon,
  });
}