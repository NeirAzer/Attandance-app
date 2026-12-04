import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/firestore_service.dart';
import '../../../models/attendance_session_model.dart';
import '../../../widgets/session_card.dart';
import '../../../widgets/custom_button.dart';
import 'session_form_screen.dart';

/// Screen untuk daftar sesi presensi (Admin & Participant)
class SessionListScreen extends StatefulWidget {
  final bool isAdmin;

  const SessionListScreen({super.key, required this.isAdmin});

  @override
  State<SessionListScreen> createState() => _SessionListScreenState();
}

class _SessionListScreenState extends State<SessionListScreen> {
  String _selectedStatus = 'all'; // all, draft, published, cancelled, completed

  @override
  Widget build(BuildContext context) {
    final firestoreService = context.read<FirestoreService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isAdmin ? 'Kelola Sesi' : 'Daftar Sesi'),
        elevation: 0,
        actions: widget.isAdmin
            ? [
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SessionFormScreen(),
                      ),
                    );
                  },
                  tooltip: 'Tambah Sesi',
                ),
              ]
            : null,
      ),
      body: Column(
        children: [
          // Filter Tabs (Admin only)
          if (widget.isAdmin) _buildFilterTabs(),

          // Session List
          Expanded(
            child: StreamBuilder<List<AttendanceSessionModel>>(
              stream: widget.isAdmin
                  ? (_selectedStatus == 'all'
                      ? firestoreService.getSessionsStream()
                      : firestoreService.getSessionsStream(status: _selectedStatus))
                  : firestoreService.getPublishedSessionsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return _buildErrorState(context, 'Gagal memuat daftar sesi');
                }

                final sessions = snapshot.data ?? [];

                if (sessions.isEmpty) {
                  return _buildEmptyState(context);
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: sessions.length,
                  itemBuilder: (context, index) {
                    final session = sessions[index];
                    return widget.isAdmin
                        ? SessionCardCompact(
                            session: session,
                            onTap: () => _navigateToSessionDetail(session),
                          )
                        : SessionCard(
                            session: session,
                            showActionButton: true,
                            actionButtonText: _getActionButtonText(session),
                            onActionPressed: () => _navigateToSessionDetail(session),
                            isAdmin: false,
                          );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SessionFormScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Buat Sesi'),
            )
          : null,
    );
  }

  Widget _buildFilterTabs() {
    final statuses = [
      {'value': 'all', 'label': 'Semua'},
      {'value': 'draft', 'label': 'Draft'},
      {'value': 'published', 'label': 'Dipublikasikan'},
      {'value': 'cancelled', 'label': 'Dibatalkan'},
      {'value': 'completed', 'label': 'Selesai'},
    ];

    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: statuses.length,
        itemBuilder: (context, index) {
          final status = statuses[index];
          final isSelected = _selectedStatus == status['value'];
          final colorScheme = Theme.of(context).colorScheme;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(status['label']!),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedStatus = status['value']!;
                });
              },
              selectedColor: colorScheme.primaryContainer,
              checkmarkColor: colorScheme.primary,
              labelStyle: TextStyle(
                color: isSelected ? colorScheme.primary : colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }

  String _getActionButtonText(AttendanceSessionModel session) {
    final timeStatus = session.getTimeStatus();
    switch (timeStatus) {
      case 'upcoming':
        return 'Lihat Detail';
      case 'checkin_open':
        return 'Check-in';
      case 'checkout_open':
        return 'Check-out';
      case 'closed':
        return 'Selesai';
      default:
        return 'Lihat Detail';
    }
  }

  void _navigateToSessionDetail(AttendanceSessionModel session) {
    // TODO: Navigate to session detail screen
    // Navigator.push(context, MaterialPageRoute(builder: (_) => SessionDetailScreen(session: session)));
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_note,
              size: 80,
              color: colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              widget.isAdmin ? 'Belum ada sesi presensi' : 'Belum ada sesi tersedia',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              widget.isAdmin
                  ? 'Buat sesi presensi pertama Anda'
                  : 'Sesi akan muncul ketika admin mempublikasikannya',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              textAlign: TextAlign.center,
            ),
            if (widget.isAdmin) ...[
              const SizedBox(height: 24),
              CustomButton(
                text: 'Buat Sesi Baru',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SessionFormScreen(),
                    ),
                  );
                },
                icon: Icons.add,
              ),
            ],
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
            const SizedBox(height: 16),
            CustomButton(
              text: 'Coba Lagi',
              onPressed: () => setState(() {}),
              variant: ButtonVariant.outline,
              icon: Icons.refresh,
            ),
          ],
        ),
      ),
    );
  }
}