import 'package:flutter/material.dart';
import '../../../models/attendance_session_model.dart';
import '../../../utils/date_helper.dart';
import '../../../widgets/custom_button.dart';

/// Screen detail sesi presensi
class SessionDetailScreen extends StatelessWidget {
  final AttendanceSessionModel session;
  final bool isAdmin;

  const SessionDetailScreen({
    super.key,
    required this.session,
    required this.isAdmin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final timeStatus = session.getTimeStatus();

    return Scaffold(
      appBar: AppBar(
        title: Text(session.title),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Badge & Title
            Row(
              children: [
                Expanded(
                  child: Text(
                    session.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildTimeStatusBadge(timeStatus),
              ],
            ),
            const SizedBox(height: 8),

            // Session Status
            if (session.isDraft || session.isCancelled || session.isCompleted) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getSessionStatusColor().withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getSessionStatusLabel(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _getSessionStatusColor(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Description
            if (session.description.isNotEmpty) ...[
              Text(
                'Deskripsi',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                session.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Location
            _buildInfoRow(
              context,
              Icons.location_on_outlined,
              'Lokasi',
              session.location,
            ),
            const SizedBox(height: 12),

            // Schedule
            Text(
              'Jadwal Kegiatan',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildScheduleItem(
              context,
              'Mulai',
              DateHelper.formatFullDateTime(session.startAt),
              Icons.play_circle_outline,
              Colors.green,
            ),
            _buildScheduleItem(
              context,
              'Selesai',
              DateHelper.formatFullDateTime(session.endAt),
              Icons.stop_circle_outlined,
              Colors.red,
            ),

            const SizedBox(height: 24),

            // Check-in Schedule
            Text(
              'Jadwal Check-in',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildScheduleItem(
              context,
              'Dibuka',
              DateHelper.formatDateTime(session.checkInOpensAt),
              Icons.login,
              Colors.blue,
            ),
            _buildScheduleItem(
              context,
              'Batas Tepat Waktu',
              DateHelper.formatDateTime(session.checkInOnTimeUntil),
              Icons.access_time,
              Colors.orange,
            ),
            _buildScheduleItem(
              context,
              'Ditutup',
              DateHelper.formatDateTime(session.checkInClosesAt),
              Icons.block,
              Colors.red,
            ),

            const SizedBox(height: 24),

            // Check-out Schedule
            Text(
              'Jadwal Check-out',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildScheduleItem(
              context,
              'Dibuka',
              DateHelper.formatDateTime(session.checkOutOpensAt),
              Icons.logout,
              Colors.blue,
            ),
            _buildScheduleItem(
              context,
              'Batas Waktu',
              DateHelper.formatDateTime(session.checkOutDueAt),
              Icons.schedule,
              Colors.orange,
            ),
            _buildScheduleItem(
              context,
              'Ditutup',
              DateHelper.formatDateTime(session.checkOutClosesAt),
              Icons.block,
              Colors.red,
            ),

            const SizedBox(height: 24),

            // Admin Actions
            if (isAdmin) ...[
              Text(
                'Aksi Admin',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Monitor Presensi',
                      onPressed: () {
                        // TODO: Navigate to monitor screen
                      },
                      variant: ButtonVariant.primary,
                      icon: Icons.people,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Edit Sesi',
                      onPressed: () {
                        // TODO: Navigate to edit form
                      },
                      variant: ButtonVariant.outline,
                      icon: Icons.edit,
                    ),
                  ),
                ],
              ),
            ],

            // Participant Action
            if (!isAdmin) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: _getParticipantActionText(timeStatus),
                  onPressed: _getParticipantAction(timeStatus),
                  variant: _getParticipantActionVariant(timeStatus),
                  size: ButtonSize.large,
                  icon: _getParticipantActionIcon(timeStatus),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTimeStatusBadge(String timeStatus) {
    Color bgColor;
    Color textColor;
    String label;
    IconData icon;

    switch (timeStatus) {
      case 'upcoming':
        bgColor = Colors.blue.withValues(alpha: 0.1);
        textColor = Colors.blue;
        label = 'Akan Datang';
        icon = Icons.schedule;
        break;
      case 'checkin_open':
        bgColor = Colors.green.withValues(alpha: 0.1);
        textColor = Colors.green;
        label = 'Check-in Dibuka';
        icon = Icons.check_circle;
        break;
      case 'checkout_open':
        bgColor = Colors.orange.withValues(alpha: 0.1);
        textColor = Colors.orange;
        label = 'Check-out Dibuka';
        icon = Icons.access_time;
        break;
      case 'closed':
        bgColor = Colors.grey.withValues(alpha: 0.1);
        textColor = Colors.grey;
        label = 'Selesai';
        icon = Icons.event_busy;
        break;
      default:
        bgColor = Colors.grey.withValues(alpha: 0.1);
        textColor = Colors.grey;
        label = timeStatus;
        icon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Color _getSessionStatusColor() {
    if (session.isDraft) return Colors.grey;
    if (session.isCancelled) return Colors.red;
    if (session.isCompleted) return Colors.purple;
    return Colors.blue;
  }

  String _getSessionStatusLabel() {
    if (session.isDraft) return 'Draft';
    if (session.isCancelled) return 'Dibatalkan';
    if (session.isCompleted) return 'Selesai';
    return 'Dipublikasikan';
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: colorScheme.onSurface.withValues(alpha: 0.5)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getParticipantActionText(String timeStatus) {
    switch (timeStatus) {
      case 'upcoming':
        return 'Sesi Belum Dimulai';
      case 'checkin_open':
        return 'Check-in Sekarang';
      case 'checkout_open':
        return 'Check-out Sekarang';
      case 'closed':
        return 'Sesi Telah Berakhir';
      default:
        return 'Tidak Tersedia';
    }
  }

  VoidCallback? _getParticipantAction(String timeStatus) {
    switch (timeStatus) {
      case 'checkin_open':
        return () {
          // TODO: Navigate to check-in screen
        };
      case 'checkout_open':
        return () {
          // TODO: Navigate to check-out screen
        };
      default:
        return null;
    }
  }

  ButtonVariant _getParticipantActionVariant(String timeStatus) {
    switch (timeStatus) {
      case 'checkin_open':
        return ButtonVariant.primary;
      case 'checkout_open':
        return ButtonVariant.secondary;
      default:
        return ButtonVariant.ghost;
    }
  }

  IconData _getParticipantActionIcon(String timeStatus) {
    switch (timeStatus) {
      case 'checkin_open':
        return Icons.login;
      case 'checkout_open':
        return Icons.logout;
      default:
        return Icons.block;
    }
  }
}