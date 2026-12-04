import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../services/firestore_service.dart';
import '../../../services/auth_service.dart';
import '../../../models/attendance_session_model.dart';
import '../../../utils/date_helper.dart';
import '../../../utils/validators.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';

/// Screen untuk membuat dan mengedit sesi presensi (Admin only)
class SessionFormScreen extends StatefulWidget {
  final AttendanceSessionModel? session; // null untuk create, not null untuk edit

  const SessionFormScreen({super.key, this.session});

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  // Date & Time controllers
  DateTime? _startAt;
  DateTime? _endAt;
  DateTime? _checkInOpensAt;
  DateTime? _checkInOnTimeUntil;
  DateTime? _checkInClosesAt;
  DateTime? _checkOutOpensAt;
  DateTime? _checkOutDueAt;
  DateTime? _checkOutClosesAt;

  String _status = 'draft';
  bool _isLoading = false;
  bool get _isEditing => widget.session != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _populateFields();
    } else {
      // Set default values untuk create baru
      final now = DateTime.now();
      _startAt = DateTime(now.year, now.month, now.day, 8, 0);
      _endAt = DateTime(now.year, now.month, now.day, 17, 0);
      _checkInOpensAt = DateTime(now.year, now.month, now.day, 7, 0);
      _checkInOnTimeUntil = DateTime(now.year, now.month, now.day, 8, 0);
      _checkInClosesAt = DateTime(now.year, now.month, now.day, 9, 0);
      _checkOutOpensAt = DateTime(now.year, now.month, now.day, 16, 0);
      _checkOutDueAt = DateTime(now.year, now.month, now.day, 17, 0);
      _checkOutClosesAt = DateTime(now.year, now.month, now.day, 18, 0);
    }
  }

  void _populateFields() {
    final session = widget.session!;
    _titleController.text = session.title;
    _descriptionController.text = session.description;
    _locationController.text = session.location;
    _startAt = session.startAt.toDate();
    _endAt = session.endAt.toDate();
    _checkInOpensAt = session.checkInOpensAt.toDate();
    _checkInOnTimeUntil = session.checkInOnTimeUntil.toDate();
    _checkInClosesAt = session.checkInClosesAt.toDate();
    _checkOutOpensAt = session.checkOutOpensAt.toDate();
    _checkOutDueAt = session.checkOutDueAt.toDate();
    _checkOutClosesAt = session.checkOutClosesAt.toDate();
    _status = session.status;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime({
    required DateTime? initialDate,
    required Function(DateTime) onSelected,
    required String label,
  }) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );

    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(initialDate ?? DateTime.now()),
      );

      if (time != null && mounted) {
        final dateTime = DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        );
        onSelected(dateTime);
      }
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    // Validasi jadwal
    final scheduleErrors = Validators.validateSessionSchedule(
      startAt: _startAt!,
      endAt: _endAt!,
      checkInOpensAt: _checkInOpensAt!,
      checkInOnTimeUntil: _checkInOnTimeUntil!,
      checkInClosesAt: _checkInClosesAt!,
      checkOutOpensAt: _checkOutOpensAt!,
      checkOutDueAt: _checkOutDueAt!,
      checkOutClosesAt: _checkOutClosesAt!,
    );

    if (scheduleErrors.values.any((e) => e != null)) {
      _showScheduleErrors(scheduleErrors);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final firestoreService = context.read<FirestoreService>();
      final authService = context.read<AuthService>();
      final uid = authService.currentUid;

      if (uid == null) throw Exception('User tidak terautentikasi');

      final sessionData = {
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'location': _locationController.text.trim(),
        'startAt': DateHelper.fromDateTime(_startAt!),
        'endAt': DateHelper.fromDateTime(_endAt!),
        'checkInOpensAt': DateHelper.fromDateTime(_checkInOpensAt!),
        'checkInOnTimeUntil': DateHelper.fromDateTime(_checkInOnTimeUntil!),
        'checkInClosesAt': DateHelper.fromDateTime(_checkInClosesAt!),
        'checkOutOpensAt': DateHelper.fromDateTime(_checkOutOpensAt!),
        'checkOutDueAt': DateHelper.fromDateTime(_checkOutDueAt!),
        'checkOutClosesAt': DateHelper.fromDateTime(_checkOutClosesAt!),
        'status': _status,
        'createdBy': uid,
              'createdAt': DateHelper.now(),
        'updatedAt': DateHelper.now(),
      };

      if (_isEditing) {
        await firestoreService.updateSession(widget.session!.id, sessionData);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sesi berhasil diperbarui')),
          );
        }
      } else {
              // Untuk create session, gunakan method createSessionFromMap yang menerima map data
              await firestoreService.createSessionFromMap(sessionData);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sesi berhasil dibuat')),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showScheduleErrors(Map<String, String?> errors) {
    final errorMessages = errors.entries
        .where((e) => e.value != null)
        .map((e) => '• ${e.value}')
        .join('\n');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Jadwal Tidak Valid'),
        content: Text(errorMessages),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Sesi' : 'Buat Sesi Baru'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Info Section
              _buildSectionTitle('Informasi Dasar'),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Judul Sesi *',
                hint: 'Contoh: Workshop Flutter',
                controller: _titleController,
                validator: Validators.validateSessionTitle,
                prefixIcon: Icons.title,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Deskripsi',
                hint: 'Deskripsi kegiatan (opsional)',
                controller: _descriptionController,
                validator: Validators.validateSessionDescription,
                prefixIcon: Icons.description,
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Lokasi *',
                hint: 'Contoh: Laboratorium Komputer',
                controller: _locationController,
                validator: Validators.validateLocation,
                prefixIcon: Icons.location_on,
              ),

              const SizedBox(height: 24),

              // Schedule Section
              _buildSectionTitle('Jadwal Kegiatan'),
              const SizedBox(height: 12),
              _buildDateTimeField(
                label: 'Waktu Mulai *',
                value: _startAt,
                onTap: () => _pickDateTime(
                  initialDate: _startAt,
                  onSelected: (dt) => setState(() => _startAt = dt),
                  label: 'Waktu Mulai',
                ),
              ),
              const SizedBox(height: 12),
              _buildDateTimeField(
                label: 'Waktu Selesai *',
                value: _endAt,
                onTap: () => _pickDateTime(
                  initialDate: _endAt,
                  onSelected: (dt) => setState(() => _endAt = dt),
                  label: 'Waktu Selesai',
                ),
              ),

              const SizedBox(height: 24),

              // Check-in Schedule
              _buildSectionTitle('Jadwal Check-in'),
              const SizedBox(height: 12),
              _buildDateTimeField(
                label: 'Check-in Dibuka *',
                value: _checkInOpensAt,
                onTap: () => _pickDateTime(
                  initialDate: _checkInOpensAt,
                  onSelected: (dt) => setState(() => _checkInOpensAt = dt),
                  label: 'Check-in Dibuka',
                ),
              ),
              const SizedBox(height: 12),
              _buildDateTimeField(
                label: 'Batas Tepat Waktu *',
                value: _checkInOnTimeUntil,
                onTap: () => _pickDateTime(
                  initialDate: _checkInOnTimeUntil,
                  onSelected: (dt) => setState(() => _checkInOnTimeUntil = dt),
                  label: 'Batas Tepat Waktu',
                ),
              ),
              const SizedBox(height: 12),
              _buildDateTimeField(
                label: 'Check-in Ditutup *',
                value: _checkInClosesAt,
                onTap: () => _pickDateTime(
                  initialDate: _checkInClosesAt,
                  onSelected: (dt) => setState(() => _checkInClosesAt = dt),
                  label: 'Check-in Ditutup',
                ),
              ),

              const SizedBox(height: 24),

              // Check-out Schedule
              _buildSectionTitle('Jadwal Check-out'),
              const SizedBox(height: 12),
              _buildDateTimeField(
                label: 'Check-out Dibuka *',
                value: _checkOutOpensAt,
                onTap: () => _pickDateTime(
                  initialDate: _checkOutOpensAt,
                  onSelected: (dt) => setState(() => _checkOutOpensAt = dt),
                  label: 'Check-out Dibuka',
                ),
              ),
              const SizedBox(height: 12),
              _buildDateTimeField(
                label: 'Batas Check-out *',
                value: _checkOutDueAt,
                onTap: () => _pickDateTime(
                  initialDate: _checkOutDueAt,
                  onSelected: (dt) => setState(() => _checkOutDueAt = dt),
                  label: 'Batas Check-out',
                ),
              ),
              const SizedBox(height: 12),
              _buildDateTimeField(
                label: 'Check-out Ditutup *',
                value: _checkOutClosesAt,
                onTap: () => _pickDateTime(
                  initialDate: _checkOutClosesAt,
                  onSelected: (dt) => setState(() => _checkOutClosesAt = dt),
                  label: 'Check-out Ditutup',
                ),
              ),

              const SizedBox(height: 24),

              // Status Section (Admin only)
              if (_isEditing) ...[
                _buildSectionTitle('Status Sesi'),
                const SizedBox(height: 12),
                _buildStatusDropdown(),
              ],

              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: _isEditing ? 'Simpan Perubahan' : 'Buat Sesi',
                  onPressed: _handleSubmit,
                  isLoading: _isLoading,
                  size: ButtonSize.large,
                  icon: _isEditing ? Icons.save : Icons.add,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.primary,
      ),
    );
  }

  Widget _buildDateTimeField({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colorScheme.outline.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              color: colorScheme.onSurface.withValues(alpha: 0.6),
              size: 20,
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
                    value != null
                        ? DateHelper.formatDateTimeFromDateTime(value)
                        : 'Pilih tanggal & waktu',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: value != null
                          ? colorScheme.onSurface
                          : colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusDropdown() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final statuses = [
      {'value': 'draft', 'label': 'Draft'},
      {'value': 'published', 'label': 'Dipublikasikan'},
      {'value': 'cancelled', 'label': 'Dibatalkan'},
      {'value': 'completed', 'label': 'Selesai'},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _status,
          isExpanded: true,
          icon: Icon(Icons.arrow_drop_down, color: colorScheme.onSurface),
          style: TextStyle(
            fontSize: 16,
            color: colorScheme.onSurface,
          ),
          items: statuses.map((status) {
            return DropdownMenuItem<String>(
              value: status['value'],
              child: Text(status['label']!),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _status = value);
            }
          },
        ),
      ),
    );
  }
}