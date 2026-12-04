import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/firestore_service.dart';
import '../../../models/attendance_record_model.dart';
import '../../../utils/date_helper.dart';
import '../../../widgets/attendance_status_badge.dart';

/// Screen riwayat presensi untuk Participant
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filterStatus = 'all'; // all, completed, checkin_only, not_checked_out

  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();
    final firestoreService = context.read<FirestoreService>();
    final uid = authService.currentUid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Presensi'),
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            initialValue: _filterStatus,
            onSelected: (value) {
              setState(() => _filterStatus = value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('Semua')),
              const PopupMenuItem(value: 'completed', child: Text('Selesai (Check-in & Check-out)')),
              const PopupMenuItem(value: 'checkin_only', child: Text('Hanya Check-in')),
              const PopupMenuItem(value: 'not_checked_out', child: Text('Belum Check-out')),
            ],
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filter',
          ),
        ],
      ),
      body: uid == null
          ? const Center(child: Text('User tidak terautentikasi'))
          : StreamBuilder<List<AttendanceRecordModel>>(
              stream: firestoreService.getParticipantAttendanceHistoryStream(uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return _buildErrorState(context, 'Gagal memuat riwayat');
                }

                final records = snapshot.data ?? [];

                // Apply filter
                List<AttendanceRecordModel> filteredRecords;
                switch (_filterStatus) {
                  case 'completed':
                    filteredRecords = records.where((r) => r.hasCheckedIn && r.hasCheckedOut).toList();
                    break;
                  case 'checkin_only':
                    filteredRecords = records.where((r) => r.hasCheckedIn && !r.hasCheckedOut).toList();
                    break;
                  case 'not_checked_out':
                    filteredRecords = records.where((r) => !r.hasCheckedOut).toList();
                    break;
                  default:
                    filteredRecords = records;
                }

                if (filteredRecords.isEmpty) {
                  return _buildEmptyState(context);
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredRecords.length,
                  itemBuilder: (context, index) {
                    final record = filteredRecords[index];
                    return _buildHistoryCard(context, record);
                  },
                );
              },
            ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, AttendanceRecordModel record) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          // TODO: Navigate to detail screen
          // Need to fetch session first
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Session Title + Overall Status
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sesi: ${record.sessionId}', // TODO: Fetch session title
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Dibuat: ${DateHelper.formatDateTime(record.createdAt)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AttendanceOverallStatusBadge(
                    checkInStatus: record.checkInStatus,
                    checkOutStatus: record.checkOutStatus,
                    hasCheckedIn: record.hasCheckedIn,
                    hasCheckedOut: record.hasCheckedOut,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Check-in & Check-out Row
              Row(
                children: [
                  // Check-in
                  Expanded(
                    child: _buildAttendanceItem(
                      context,
                      'Check-in',
                      Icons.login,
                      record.hasCheckedIn
                          ? DateHelper.formatDateTime(record.checkInAt!)
                          : 'Belum',
                      record.hasCheckedIn
                          ? (record.checkInStatus == 'on_time' ? Colors.green : Colors.red)
                          : Colors.grey,
                      record.hasCheckedIn
                          ? (record.checkInStatus == 'on_time' ? 'Tepat Waktu' : 'Terlambat')
                          : 'Belum Check-in',
                    ),
                  ),

                  // Divider
                  Container(
                    height: 60,
                    width: 1,
                    color: colorScheme.outline.withValues(alpha: 0.3),
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                  ),

                  // Check-out
                  Expanded(
                    child: _buildAttendanceItem(
                      context,
                      'Check-out',
                      Icons.logout,
                      record.hasCheckedOut
                          ? DateHelper.formatDateTime(record.checkOutAt!)
                          : 'Belum',
                      record.hasCheckedOut
                          ? (record.checkOutStatus == 'on_time'
                              ? Colors.green
                              : record.checkOutStatus == 'late'
                                  ? Colors.orange
                                  : Colors.blue)
                          : Colors.grey,
                      record.hasCheckedOut
                          ? (record.checkOutStatus == 'on_time'
                              ? 'Tepat Waktu'
                              : record.checkOutStatus == 'late'
                                  ? 'Terlambat'
                                  : 'Selesai')
                          : 'Belum Check-out',
                    ),
                  ),
                ],
              ),

              // Photo indicators
              if (record.checkInPhotoPath != null || record.checkOutPhotoPath != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (record.checkInPhotoPath != null)
                      _buildPhotoChip(context, 'Foto Check-in', Icons.photo, Colors.blue),
                    if (record.checkOutPhotoPath != null)
                      _buildPhotoChip(context, 'Foto Check-out', Icons.photo, Colors.green),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceItem(
    BuildContext context,
    String label,
    IconData icon,
    String time,
    Color color,
    String status,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          time,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoChip(BuildContext context, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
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
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    String title;
    String subtitle;
    IconData icon;

    switch (_filterStatus) {
      case 'completed':
        title = 'Belum ada presensi selesai';
        subtitle = 'Presensi dengan check-in dan check-out akan muncul di sini';
        icon = Icons.check_circle_outline;
        break;
      case 'checkin_only':
        title = 'Belum ada hanya check-in';
        subtitle = 'Presensi yang hanya check-in tanpa check-out';
        icon = Icons.login;
        break;
      case 'not_checked_out':
        title = 'Semua sudah check-out';
        subtitle = 'Tidak ada presensi yang belum check-out';
        icon = Icons.done_all;
        break;
      default:
        title = 'Belum ada riwayat presensi';
        subtitle = 'Riwayat akan muncul setelah Anda melakukan presensi';
        icon = Icons.history;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: colorScheme.onSurface.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: colorScheme.error),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(color: colorScheme.error, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}