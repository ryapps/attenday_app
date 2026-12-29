import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/widgets/gawen_card.dart';
import '../../../../core/widgets/gawen_empty_state.dart';
import '../../../../core/widgets/gawen_loading.dart';
import '../../../../core/widgets/gawen_page.dart';
import '../../../../core/widgets/gawen_text.dart';
import '../../domain/entities/attendance_entity.dart';
import '../bloc/attendance_history_bloc.dart';
import '../widgets/attendance_month_selector.dart';

class AttendanceHistoryPage extends StatefulWidget {
  const AttendanceHistoryPage({super.key});

  @override
  State<AttendanceHistoryPage> createState() => _AttendanceHistoryPageState();
}

class _AttendanceHistoryPageState extends State<AttendanceHistoryPage> {
  late DateTime _month;
  AttendanceStatus? _status;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) => GawenPage(
    appBar: const GawenAppBar(
      title: 'Riwayat Absensi',
      subtitle: 'Lihat catatan kehadiranmu.',
      isLeadingEnabled: true,
    ),
    scrollable: false,
    child: AttendanceHistoryTab(
      month: _month,
      status: _status,
      onMonthChanged: (month) => setState(() => _month = month),
      onStatusChanged: (status) => setState(() => _status = status),
    ),
  );
}

class AttendanceHistoryTab extends StatefulWidget {
  const AttendanceHistoryTab({
    super.key,
    required this.month,
    required this.status,
    required this.onMonthChanged,
    required this.onStatusChanged,
  });

  final DateTime month;
  final AttendanceStatus? status;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<AttendanceStatus?> onStatusChanged;

  @override
  State<AttendanceHistoryTab> createState() => _AttendanceHistoryTabState();
}

class _AttendanceHistoryTabState extends State<AttendanceHistoryTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void didUpdateWidget(covariant AttendanceHistoryTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_sameMonth(oldWidget.month, widget.month) ||
        oldWidget.status != widget.status) {
      _load();
    }
  }

  String get _startDate => GawenDateFormatter.apiDate(
    DateTime(widget.month.year, widget.month.month),
  );
  String get _endDate => GawenDateFormatter.apiDate(
    DateTime(widget.month.year, widget.month.month + 1, 0),
  );

  void _load({int page = 1}) {
    context.read<AttendanceHistoryBloc>().add(
      AttendanceHistoryLoadRequested(
        startDate: _startDate,
        endDate: _endDate,
        status: widget.status,
        page: page,
      ),
    );
  }

  Future<void> _refresh() async {
    final bloc = context.read<AttendanceHistoryBloc>();
    final requestFinished = bloc.stream.firstWhere(
      (state) =>
          state.loadStatus == AttendanceHistoryLoadStatus.loaded ||
          state.loadStatus == AttendanceHistoryLoadStatus.empty ||
          state.loadStatus == AttendanceHistoryLoadStatus.failure,
    );
    bloc.add(
      AttendanceHistoryRefreshRequested(
        startDate: _startDate,
        endDate: _endDate,
        status: widget.status,
      ),
    );
    await requestFinished;
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<AttendanceHistoryBloc, AttendanceHistoryState>(
    builder: (context, state) => RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        key: const ValueKey('attendance-history-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const GawenSectionTitle('Riwayat Absensi'),
          const SizedBox(height: GawenSpacing.xs),
          const GawenCaption('Lihat catatan kehadiranmu.'),
          const SizedBox(height: GawenSpacing.sm),
          AttendanceMonthSelector(
            month: widget.month,
            onChanged: widget.onMonthChanged,
          ),
          const SizedBox(height: GawenSpacing.sm),
          _StatusFilter(
            selected: widget.status,
            onSelected: widget.onStatusChanged,
          ),
          const SizedBox(height: GawenSpacing.sm),
          const GawenCaption(
            'Jam kejadian mengikuti zona waktu perangkat. Zona waktu jadwal tidak disertakan pada catatan absensi.',
          ),
          const SizedBox(height: GawenSpacing.md),
          if (state.loadStatus == AttendanceHistoryLoadStatus.initial ||
              state.loadStatus == AttendanceHistoryLoadStatus.loading)
            const GawenLoading(message: 'Memuat riwayat')
          else if (state.loadStatus == AttendanceHistoryLoadStatus.failure &&
              state.attendances.isEmpty)
            GawenEmptyState(
              title: 'Gagal memuat riwayat',
              description:
                  state.message ??
                  'Terjadi kendala saat mengambil riwayat absensi.',
              icon: CupertinoIcons.exclamationmark_circle,
              actionLabel: 'Coba Lagi',
              onAction: _refresh,
            )
          else if (state.loadStatus == AttendanceHistoryLoadStatus.empty)
            const GawenEmptyState(
              title: 'Belum ada riwayat absensi',
              description:
                  'Tidak ada catatan pada bulan dan filter yang dipilih.',
              icon: CupertinoIcons.calendar_badge_minus,
            )
          else ...[
            if (state.loadStatus == AttendanceHistoryLoadStatus.failure)
              _HistoryErrorNotice(
                message: state.message ?? 'Riwayat gagal dimuat.',
                onRetry: () => _load(page: (state.pagination?.page ?? 1) + 1),
              ),
            for (final attendance in state.attendances) ...[
              _AttendanceHistoryItem(attendance: attendance),
              const SizedBox(height: GawenSpacing.sm),
            ],
            if (state.loadStatus == AttendanceHistoryLoadStatus.loadingMore)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: GawenSpacing.md),
                child: Center(child: CircularProgressIndicator()),
              )
            else if ((state.pagination?.page ?? 1) <
                (state.pagination?.totalPages ?? 1))
              OutlinedButton(
                onPressed: () => _load(page: (state.pagination?.page ?? 1) + 1),
                child: const Text('Muat lebih banyak'),
              ),
          ],
          const SizedBox(height: GawenSpacing.lg),
        ],
      ),
    ),
  );

  bool _sameMonth(DateTime first, DateTime second) =>
      first.year == second.year && first.month == second.month;
}

class _HistoryErrorNotice extends StatelessWidget {
  const _HistoryErrorNotice({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => GawenCard(
    child: Row(
      children: [
        Expanded(child: GawenCaption(message)),
        TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
      ],
    ),
  );
}

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.selected, required this.onSelected});

  final AttendanceStatus? selected;
  final ValueChanged<AttendanceStatus?> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        _FilterChip(
          label: 'Semua',
          selected: selected == null,
          onTap: () => onSelected(null),
        ),
        for (final status in const [
          AttendanceStatus.present,
          AttendanceStatus.late,
          AttendanceStatus.absent,
          AttendanceStatus.incomplete,
        ])
          _FilterChip(
            label: _statusLabel(status),
            selected: selected == status,
            onTap: () => onSelected(status),
          ),
      ],
    ),
  );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: GawenSpacing.sm),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      labelStyle: TextStyle(
        color: selected ? GawenColors.primaryDark : GawenColors.muted,
        fontWeight: FontWeight.w700,
      ),
      backgroundColor: GawenColors.surface,
      selectedColor: GawenColors.primarySoft,
      side: BorderSide(
        color: selected ? GawenColors.primary : GawenColors.border,
      ),
      shape: const StadiumBorder(),
    ),
  );
}

class _AttendanceHistoryItem extends StatelessWidget {
  const _AttendanceHistoryItem({required this.attendance});

  final AttendanceEntity attendance;

  @override
  Widget build(BuildContext context) => GawenCard(
    onTap: () => context.push(AppRoutes.attendanceDetailPath(attendance.id)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: GawenSectionTitle(_workDateLabel(attendance.workDate)),
            ),
            Text(
              _statusLabel(attendance.status),
              style: TextStyle(
                color: _statusColor(attendance.status),
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: GawenSpacing.sm),
        if (attendance.scheduleSnapshot.startTime != null ||
            attendance.scheduleSnapshot.endTime != null)
          GawenCaption(
            'Jadwal ${attendance.scheduleSnapshot.startTime ?? '--'} - '
            '${attendance.scheduleSnapshot.endTime ?? '--'}'
            ' · zona waktu tidak tersedia',
          ),
        const SizedBox(height: GawenSpacing.xs),
        GawenCaption(
          'Masuk: ${_eventTime(attendance.checkInAt)}  ·  '
          'Keluar: ${_eventTime(attendance.checkOutAt)}',
        ),
      ],
    ),
  );

  String _workDateLabel(String? value) {
    final date = value == null ? null : DateTime.tryParse('${value}T00:00:00');
    return date == null
        ? 'Tanggal tidak tersedia'
        : '${GawenDateFormatter.weekday(date)}, '
              '${GawenDateFormatter.longDate(date)}';
  }

  String _eventTime(DateTime? value) => value == null
      ? 'Belum tercatat'
      : DateFormat('HH.mm', 'id_ID').format(value.toLocal());
}

String _statusLabel(AttendanceStatus status) => switch (status) {
  AttendanceStatus.present => 'Hadir',
  AttendanceStatus.late => 'Terlambat',
  AttendanceStatus.incomplete => 'Tidak Lengkap',
  AttendanceStatus.absent => 'Tidak Hadir',
};

Color _statusColor(AttendanceStatus status) => switch (status) {
  AttendanceStatus.present => GawenColors.primary,
  AttendanceStatus.late => GawenColors.warning,
  AttendanceStatus.incomplete => GawenColors.muted,
  AttendanceStatus.absent => GawenColors.error,
};
