import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/widgets/gawen_card.dart';
import '../../../../core/widgets/gawen_empty_state.dart';
import '../../../../core/widgets/gawen_loading.dart';
import '../../../../core/widgets/gawen_page.dart';
import '../../../../core/widgets/gawen_text.dart';
import '../../domain/entities/attendance_entity.dart';
import '../bloc/attendance_detail_bloc.dart';

class AttendanceDetailPage extends StatefulWidget {
  const AttendanceDetailPage({super.key, required this.attendanceId});
  final String attendanceId;

  @override
  State<AttendanceDetailPage> createState() => _AttendanceDetailPageState();
}

class _AttendanceDetailPageState extends State<AttendanceDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AttendanceDetailBloc>().add(
          AttendanceDetailLoadRequested(widget.attendanceId),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => GawenPage(
    appBar: const GawenAppBar(title: 'Detail Absensi', isLeadingEnabled: true),
    child: BlocBuilder<AttendanceDetailBloc, AttendanceDetailState>(
      builder: (context, state) {
        if (state.loadStatus == AttendanceDetailLoadStatus.loading) {
          return const GawenLoading(message: 'Memuat detail absensi');
        }
        if (state.loadStatus == AttendanceDetailLoadStatus.failure) {
          return GawenEmptyState(
            title: 'Gagal memuat detail',
            description: state.message ?? 'Detail absensi tidak dapat dimuat.',
            icon: CupertinoIcons.exclamationmark_circle,
            actionLabel: 'Coba Lagi',
            onAction: () => context.read<AttendanceDetailBloc>().add(
              AttendanceDetailLoadRequested(widget.attendanceId),
            ),
          );
        }
        final attendance = state.attendance;
        if (attendance == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GawenCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GawenSectionTitle(_workDate(attendance)),
                  const SizedBox(height: GawenSpacing.md),
                  _InfoRow(
                    label: 'Jam jadwal',
                    value:
                        '${attendance.scheduleSnapshot.startTime ?? '--'} - '
                        '${attendance.scheduleSnapshot.endTime ?? '--'}',
                  ),
                  _InfoRow(label: 'Status', value: _status(attendance.status)),
                  _InfoRow(
                    label: 'Check-in',
                    value: _event(attendance.checkInAt),
                  ),
                  _InfoRow(
                    label: 'Check-out',
                    value: _event(attendance.checkOutAt),
                  ),
                  const GawenCaption(
                    'Nama shift dan zona waktu jadwal tidak disertakan pada data detail absensi.',
                  ),
                  if (attendance.checkInAccuracyMeters != null)
                    _InfoRow(
                      label: 'Akurasi check-in',
                      value:
                          '${attendance.checkInAccuracyMeters!.toStringAsFixed(1)} m',
                    ),
                  if (attendance.checkOutAccuracyMeters != null)
                    _InfoRow(
                      label: 'Akurasi check-out',
                      value:
                          '${attendance.checkOutAccuracyMeters!.toStringAsFixed(1)} m',
                    ),
                ],
              ),
            ),
            const SizedBox(height: GawenSpacing.lg),
            GawenCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const GawenSectionTitle('Bukti selfie'),
                  const SizedBox(height: GawenSpacing.sm),
                  GawenCaption(
                    'Check-in: ${attendance.evidence.checkInAvailable ? 'tersedia' : 'tidak tersedia'}',
                  ),
                  GawenCaption(
                    'Check-out: ${attendance.evidence.checkOutAvailable ? 'tersedia' : 'tidak tersedia'}',
                  ),
                  const SizedBox(height: GawenSpacing.sm),
                  const GawenCaption(
                    'Foto disimpan sebagai bukti privat. Endpoint akses evidence belum tersedia.',
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );

  String _workDate(AttendanceEntity attendance) {
    final value = attendance.workDate;
    final date = value == null ? null : DateTime.tryParse('${value}T00:00:00');
    return date == null
        ? 'Tanggal kerja tidak tersedia'
        : DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
  }

  String _event(DateTime? value) => value == null
      ? '--'
      : DateFormat('d MMM yyyy, HH.mm', 'id_ID').format(value.toLocal());

  String _status(AttendanceStatus status) => switch (status) {
    AttendanceStatus.present => 'Hadir',
    AttendanceStatus.late => 'Terlambat',
    AttendanceStatus.incomplete => 'Tidak Lengkap',
    AttendanceStatus.absent => 'Tidak Hadir',
  };
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: GawenSpacing.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 130, child: GawenCaption(label)),
        Expanded(child: GawenBodyText(value)),
      ],
    ),
  );
}
