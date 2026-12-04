import 'package:flutter/material.dart';
import '../models/attendance_session_model.dart';
import '../utils/date_helper.dart';

/// Card untuk menampilkan informasi sesi presensi
class SessionCard extends StatelessWidget {
  final AttendanceSessionModel session;
  final VoidCallback? onTap;
  final bool showActionButton;
  final String? actionButtonText;
  final VoidCallback? onActionPressed;
  final bool isAdmin;

  const SessionCard({
    super.key,
    required this.session,
    this.onTap,
    this.showActionButton = false,
    this.actionButtonText,
    this.onActionPressed,
    this.isAdmin = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final timeStatus = session.getTimeStatus();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Title + Status Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      session.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  _buildStatusBadge(timeStatus),
                ],
              ),
              const SizedBox(height: 8),

              // Description
              if (session.description.isNotEmpty) ...[
                Text(
                  session.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
              ],

              // Location & Time Info
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      session.location,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Schedule Info
              _buildScheduleRow(
                context,
                'Mulai',
                DateHelper.formatDateTime(session.startAt),
                Icons.play_circle_outline,
              ),
              _buildScheduleRow(
                context,
                'Selesai',
                DateHelper.formatDateTime(session.endAt),
                Icons.stop_circle_outlined,
              ),

              // Check-in/out schedule (hanya untuk participant atau detail)
              if (!isAdmin) ...[
                const Divider(height: 16),
                _buildScheduleRow(
                  context,
                  'Check-in',
                  '${DateHelper.formatTime(session.checkInOpensAt)} - ${DateHelper.formatTime(session.checkInClosesAt)}',
                  Icons.login,
                ),
                _buildScheduleRow(
                  context,
                  'Check-out',
                  '${DateHelper.formatTime(session.checkOutOpensAt)} - ${DateHelper.formatTime(session.checkOutClosesAt)}',
                  Icons.logout,
                ),
              ],

              // Action Button
              if (showActionButton && onActionPressed != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onActionPressed,
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    label: Text(actionButtonText ?? 'Lihat Detail'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String timeStatus) {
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

    // Override untuk status sesi khusus
    if (session.isDraft) {
      bgColor = Colors.grey.withValues(alpha: 0.1);
      textColor = Colors.grey;
      label = 'Draft';
      icon = Icons.edit;
    } else if (session.isCancelled) {
      bgColor = Colors.red.withValues(alpha: 0.1);
      textColor = Colors.red;
      label = 'Dibatalkan';
      icon = Icons.cancel;
    } else if (session.isCompleted) {
      bgColor = Colors.purple.withValues(alpha: 0.1);
      textColor = Colors.purple;
      label = 'Selesai';
      icon = Icons.check_circle_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: colorScheme.onSurface.withValues(alpha: 0.5)),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 13,
              color: colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// Card sederhana untuk daftar sesi (compact version)
class SessionCardCompact extends StatelessWidget {
  final AttendanceSessionModel session;
  final VoidCallback? onTap;

  const SessionCardCompact({
    super.key,
    required this.session,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final timeStatus = session.getTimeStatus();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(timeStatus).withValues(alpha: 0.1),
          child: Icon(
            _getStatusIcon(timeStatus),
            color: _getStatusColor(timeStatus),
            size: 20,
          ),
        ),
        title: Text(
          session.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              session.location,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            Text(
              DateHelper.formatDateTime(session.startAt),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        trailing: _buildStatusChip(timeStatus),
      ),
    );
  }

  Color _getStatusColor(String timeStatus) {
    switch (timeStatus) {
      case 'upcoming':
        return Colors.blue;
      case 'checkin_open':
        return Colors.green;
      case 'checkout_open':
        return Colors.orange;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String timeStatus) {
    switch (timeStatus) {
      case 'upcoming':
        return Icons.schedule;
      case 'checkin_open':
        return Icons.check_circle;
      case 'checkout_open':
        return Icons.access_time;
      case 'closed':
        return Icons.event_busy;
      default:
        return Icons.help;
    }
  }

  Widget _buildStatusChip(String timeStatus) {
    String label;
    Color color;

    if (session.isDraft) {
      label = 'Draft';
      color = Colors.grey;
    } else if (session.isCancelled) {
      label = 'Batal';
      color = Colors.red;
    } else if (session.isCompleted) {
      label = 'Selesai';
      color = Colors.purple;
    } else {
      switch (timeStatus) {
        case 'upcoming':
          label = 'Akan Datang';
          color = Colors.blue;
          break;
        case 'checkin_open':
          label = 'Check-in';
          color = Colors.green;
          break;
        case 'checkout_open':
          label = 'Check-out';
          color = Colors.orange;
          break;
        case 'closed':
          label = 'Selesai';
          color = Colors.grey;
          break;
        default:
          label = timeStatus;
          color = Colors.grey;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}