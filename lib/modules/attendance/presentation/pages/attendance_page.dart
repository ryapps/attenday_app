import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/widgets/gawen_button.dart';
import '../../../../core/widgets/gawen_card.dart';
import '../../../../core/widgets/gawen_loading.dart';
import '../../../../core/widgets/gawen_page.dart';
import '../../../../core/widgets/gawen_text.dart';
import '../../../../core/widgets/main_navigation.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../schedule/domain/entities/my_schedule_entity.dart';
import '../../domain/entities/attendance_entity.dart';
import '../bloc/attendance_action_bloc.dart' as action;
import '../bloc/attendance_history_bloc.dart';
import '../bloc/attendance_statistics_bloc.dart';
import '../bloc/attendance_status_bloc.dart';
import '../widgets/attendance_month_selector.dart';
import 'attendance_history_page.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  int _selectedTab = 0;
  late DateTime _selectedMonth;
  AttendanceStatus? _historyStatus;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AttendanceStatusBloc>().add(
          const AttendanceStatusLoadRequested(),
        );
        context.read<AttendanceStatisticsBloc>().add(
          AttendanceStatisticsMonthRequested(_selectedMonth),
        );
      }
    });
  }

  void _selectMonth(DateTime month) {
    final normalized = DateTime(month.year, month.month);
    if (normalized.isAfter(DateTime.now())) return;
    setState(() => _selectedMonth = normalized);
    context.read<AttendanceStatisticsBloc>().add(
      AttendanceStatisticsMonthRequested(normalized),
    );
  }

  void _attendanceActionSucceeded() {
    context.read<AttendanceStatusBloc>().add(
      const AttendanceStatusRefreshRequested(),
    );
    context.read<AttendanceStatisticsBloc>().add(
      AttendanceStatisticsMonthRequested(_selectedMonth),
    );
    context.read<AttendanceHistoryBloc>().add(
      AttendanceHistoryRefreshRequested(
        startDate: GawenDateFormatter.apiDate(_selectedMonth),
        endDate: GawenDateFormatter.apiDate(
          DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0),
        ),
        status: _historyStatus,
      ),
    );
  }

  Future<void> _refresh() async {
    final statusBloc = context.read<AttendanceStatusBloc>();
    final requestFinished = statusBloc.stream.firstWhere(
      (state) =>
          state.loadStatus != AttendanceStatusLoadStatus.loading &&
          state.loadStatus != AttendanceStatusLoadStatus.initial,
    );
    statusBloc.add(const AttendanceStatusRefreshRequested());
    context.read<AttendanceStatisticsBloc>().add(
      AttendanceStatisticsMonthRequested(_selectedMonth),
    );
    await requestFinished;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    return GawenPage(
      appBar: GawenAppBar(
        title: 'Absensi',
        subtitle: 'Pantau kehadiran dan aktivitas kerjamu.',
      ),
      bottomNavigationBar: MainNavigation(
        isOwner: auth.isOwner,
        currentPath: AppRoutes.attendance,
      ),
      scrollable: false,
      padding: const EdgeInsets.symmetric(horizontal: GawenSpacing.pageHorizontal, vertical:0),
      child: Column(
        children: [
          const SizedBox(height: GawenSpacing.md),
          _AttendanceTabs(
            selectedIndex: _selectedTab,
            onSelected: (index) => setState(() => _selectedTab = index),
          ),
          const SizedBox(height: GawenSpacing.md),
          Expanded(
            child: IndexedStack(
              index: _selectedTab,
              children: [
                _AttendanceDashboardTab(
                  month: _selectedMonth,
                  onMonthChanged: _selectMonth,
                  onRefresh: _refresh,
                  onActionSucceeded: _attendanceActionSucceeded,
                ),
                AttendanceHistoryTab(
                  month: _selectedMonth,
                  status: _historyStatus,
                  onMonthChanged: _selectMonth,
                  onStatusChanged: (status) =>
                      setState(() => _historyStatus = status),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceTabs extends StatelessWidget {
  const _AttendanceTabs({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(GawenSpacing.xs),
    decoration: BoxDecoration(
      color: GawenColors.primarySoft,
      borderRadius: BorderRadius.circular(GawenRadius.md),
    ),
    child: Row(
      children: [
        _AttendanceTab(
          key: const ValueKey('attendance-tab-dashboard'),
          label: 'Absensi',
          selected: selectedIndex == 0,
          onTap: () => onSelected(0),
        ),
        _AttendanceTab(
          key: const ValueKey('attendance-tab-history'),
          label: 'Riwayat',
          selected: selectedIndex == 1,
          onTap: () => onSelected(1),
        ),
      ],
    ),
  );
}

class _AttendanceTab extends StatelessWidget {
  const _AttendanceTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? GawenColors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(GawenRadius.sm),
        child: InkWell(
          borderRadius: BorderRadius.circular(GawenRadius.sm),
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? GawenColors.primaryDark : GawenColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _AttendanceDashboardTab extends StatelessWidget {
  const _AttendanceDashboardTab({
    required this.month,
    required this.onMonthChanged,
    required this.onRefresh,
    required this.onActionSucceeded,
  });

  final DateTime month;
  final ValueChanged<DateTime> onMonthChanged;
  final Future<void> Function() onRefresh;
  final VoidCallback onActionSucceeded;

  @override
  Widget build(BuildContext context) =>
      BlocListener<action.AttendanceActionBloc, action.AttendanceActionState>(
        listenWhen: (previous, current) =>
            previous.status != action.AttendanceActionStatus.success &&
            current.status == action.AttendanceActionStatus.success,
        listener: (context, _) => onActionSucceeded(),
        child: RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView(
            key: const ValueKey('attendance-dashboard-scroll'),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              AttendanceMonthSelector(month: month, onChanged: onMonthChanged),
              const SizedBox(height: GawenSpacing.md),
              const GawenSectionTitle('Ringkasan bulanan'),
              const SizedBox(height: GawenSpacing.sm),
              _AttendanceStatisticsSection(month: month),
              const SizedBox(height: GawenSpacing.lg),
              const GawenSectionTitle('Status hari ini'),
              const SizedBox(height: GawenSpacing.sm),
              BlocBuilder<AttendanceStatusBloc, AttendanceStatusState>(
                builder: (context, state) {
                  if (state.loadStatus == AttendanceStatusLoadStatus.loading &&
                      state.status == null) {
                    return const GawenLoading(message: 'Memuat status absensi');
                  }
                  if (state.loadStatus == AttendanceStatusLoadStatus.failure &&
                      state.status == null) {
                    return _LoadFailureCard(
                      title: 'Status absensi tidak tersedia',
                      message:
                          state.message ??
                          'Terjadi kendala saat mengambil status absensi.',
                      onRetry: () => context.read<AttendanceStatusBloc>().add(
                        const AttendanceStatusRefreshRequested(),
                      ),
                    );
                  }
                  final status = state.status;
                  if (status == null) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (state.loadStatus ==
                          AttendanceStatusLoadStatus.failure)
                        _InlineError(
                          message: state.message ?? 'Status gagal diperbarui.',
                          onRetry: () => context
                              .read<AttendanceStatusBloc>()
                              .add(const AttendanceStatusRefreshRequested()),
                        ),
                      _StatusCard(
                        status: status,
                        schedules: state.todaySchedules,
                        scheduleMessage: state.scheduleMessage,
                      ),
                      const SizedBox(height: GawenSpacing.md),
                      _TodayTimeline(
                        status: status,
                        attendances: state.todayAttendances,
                        message: state.timelineMessage,
                      ),
                      const SizedBox(height: GawenSpacing.md),
                      _ActionArea(
                        status: status,
                        activeAttendanceId: state.activeAttendanceId,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: GawenSpacing.lg),
            ],
          ),
        ),
      );
}

class _AttendanceStatisticsSection extends StatelessWidget {
  const _AttendanceStatisticsSection({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AttendanceStatisticsBloc, AttendanceStatisticsState>(
        builder: (context, state) {
          if (state.loadStatus == AttendanceStatisticsLoadStatus.initial ||
              state.loadStatus == AttendanceStatisticsLoadStatus.loading) {
            return const GawenCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GawenCaption('Memuat seluruh catatan bulan ini...'),
                  SizedBox(height: GawenSpacing.sm),
                  LinearProgressIndicator(),
                ],
              ),
            );
          }
          if (state.loadStatus == AttendanceStatisticsLoadStatus.failure) {
            return _LoadFailureCard(
              title: 'Statistik belum dapat dihitung',
              message:
                  state.message ??
                  'Riwayat absensi bulan ini belum berhasil dimuat lengkap.',
              onRetry: () => context.read<AttendanceStatisticsBloc>().add(
                AttendanceStatisticsMonthRequested(month),
              ),
            );
          }
          final statistics = state.statistics;
          if (statistics == null) return const SizedBox.shrink();
          return LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - GawenSpacing.md) / 2;
              return Wrap(
                spacing: GawenSpacing.md,
                runSpacing: GawenSpacing.md,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: _StatisticCard(
                      label: 'Hadir',
                      value: statistics.present,
                      color: GawenColors.primary,
                      background: GawenColors.primarySoft,
                      icon: CupertinoIcons.checkmark_circle,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _StatisticCard(
                      label: 'Terlambat',
                      value: statistics.late,
                      color: GawenColors.warning,
                      background: GawenColors.warningSoft,
                      icon: CupertinoIcons.clock,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _StatisticCard(
                      label: 'Tidak Hadir',
                      value: statistics.absent,
                      color: GawenColors.error,
                      background: GawenColors.errorSoft,
                      icon: CupertinoIcons.xmark_circle,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _StatisticCard(
                      label: 'Tidak Lengkap',
                      value: statistics.incomplete,
                      color: GawenColors.muted,
                      background: GawenColors.background,
                      icon: CupertinoIcons.exclamationmark_circle,
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
}

class _StatisticCard extends StatelessWidget {
  const _StatisticCard({
    required this.label,
    required this.value,
    required this.color,
    required this.background,
    required this.icon,
  });

  final String label;
  final int value;
  final Color color;
  final Color background;
  final IconData icon;

  @override
  Widget build(BuildContext context) => GawenCard(
    padding: const EdgeInsets.all(GawenSpacing.md),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(GawenRadius.sm),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: GawenSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$value',
                style: TextStyle(
                  color: color,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GawenTextStyles.caption,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _LoadFailureCard extends StatelessWidget {
  const _LoadFailureCard({
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => GawenCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GawenSectionTitle(
          title,
          style: const TextStyle(color: GawenColors.error),
        ),
        const SizedBox(height: GawenSpacing.xs),
        GawenCaption(message),
        const SizedBox(height: GawenSpacing.sm),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(CupertinoIcons.refresh),
          label: const Text('Coba lagi'),
        ),
      ],
    ),
  );
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: GawenSpacing.sm),
    child: Row(
      children: [
        Expanded(child: GawenCaption(message)),
        TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
      ],
    ),
  );
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.status,
    required this.schedules,
    required this.scheduleMessage,
  });

  final AttendanceStatusEntity status;
  final List<MyScheduleEntity> schedules;
  final String? scheduleMessage;

  @override
  Widget build(BuildContext context) => GawenCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GawenSectionTitle(_stateTitle(status.state)),
        const SizedBox(height: GawenSpacing.sm),
        GawenCaption(_stateDescription(status)),
        if (scheduleMessage != null) ...[
          const SizedBox(height: GawenSpacing.sm),
          GawenCaption('Informasi jadwal tidak dapat dimuat: $scheduleMessage'),
        ],
        for (final schedule in schedules) ...[
          const SizedBox(height: GawenSpacing.md),
          Row(
            children: [
              const Icon(
                CupertinoIcons.calendar,
                size: 18,
                color: GawenColors.primary,
              ),
              const SizedBox(width: GawenSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GawenBodyText(
                      schedule.shift?.name ?? 'Nama shift tidak tersedia',
                    ),
                    GawenCaption(
                      '${schedule.startTimeSnapshot} - '
                      '${schedule.endTimeSnapshot}',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        if (status.assignments.isNotEmpty) ...[
          const SizedBox(height: GawenSpacing.lg),
          for (final assignment in status.assignments)
            Padding(
              padding: const EdgeInsets.only(bottom: GawenSpacing.sm),
              child: Row(
                children: [
                  Icon(
                    assignment.state == AttendanceActionKind.unavailable
                        ? CupertinoIcons.exclamationmark_circle
                        : CupertinoIcons.checkmark_circle,
                    size: 18,
                    color: assignment.state == AttendanceActionKind.unavailable
                        ? GawenColors.warning
                        : GawenColors.primary,
                  ),
                  const SizedBox(width: GawenSpacing.sm),
                  Expanded(
                    child: GawenCaption(
                      '${_stateTitle(assignment.state)}'
                      '${assignment.reason == 'ASSIGNMENT_TIMEZONE_NOT_VERIFIED' ? ' · Jadwal belum terverifikasi' : ''}',
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    ),
  );

  String _stateTitle(AttendanceActionKind state) => switch (state) {
    AttendanceActionKind.notScheduled => 'Tidak Ada Jadwal Hari Ini',
    AttendanceActionKind.beforeCheckInWindow => 'Jendela check-in belum dibuka',
    AttendanceActionKind.checkInAvailable =>
      'Belum Check-in · Check-in tersedia',
    AttendanceActionKind.checkInExpired => 'Check-in sudah berakhir',
    AttendanceActionKind.waitingForCheckOut =>
      'Sudah Check-in · Menunggu Check-out',
    AttendanceActionKind.checkOutAvailable => 'Siap check-out',
    AttendanceActionKind.completed => 'Absensi Selesai',
    AttendanceActionKind.absent => 'Tidak Hadir',
    AttendanceActionKind.incomplete => 'Absensi Belum Lengkap',
    AttendanceActionKind.unavailable => 'Absensi belum tersedia',
  };

  String _stateDescription(
    AttendanceStatusEntity status,
  ) => switch (status.reason) {
    'ASSIGNMENT_TIMEZONE_NOT_VERIFIED' =>
      'Snapshot waktu shift belum terverifikasi. Absensi belum dapat digunakan.',
    'TEMPORARILY_UNAVAILABLE' || 'ATTENDANCE_UNAVAILABLE' =>
      'Layanan bukti absensi sementara tidak tersedia.',
    _ => switch (status.state) {
      AttendanceActionKind.checkInAvailable =>
        'Lokasi dan selfie wajib tersedia untuk check-in.',
      AttendanceActionKind.checkOutAvailable =>
        'Lokasi dan selfie wajib tersedia untuk check-out.',
      AttendanceActionKind.waitingForCheckOut =>
        'Check-out hanya dapat dilakukan pada atau setelah jam selesai shift.',
      AttendanceActionKind.completed =>
        'Check-in dan check-out sudah tercatat.',
      _ => 'Status absensi diperbarui langsung dari server.',
    },
  };
}

class _TodayTimeline extends StatelessWidget {
  const _TodayTimeline({
    required this.status,
    required this.attendances,
    required this.message,
  });

  final AttendanceStatusEntity status;
  final List<AttendanceEntity> attendances;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final events = <({String label, DateTime time})>[];
    for (final attendance in attendances) {
      final checkIn = attendance.checkInAt;
      final checkOut = attendance.checkOutAt;
      final workDateIsToday =
          attendance.workDate == GawenDateFormatter.apiDate(today);
      if (checkIn != null && (workDateIsToday || _isToday(checkIn, today))) {
        events.add((label: 'Check-in', time: checkIn));
      }
      if (checkOut != null && (workDateIsToday || _isToday(checkOut, today))) {
        events.add((label: 'Check-out', time: checkOut));
      }
    }
    events.sort((first, second) => first.time.compareTo(second.time));

    final hasCheckIn =
        attendances.any((attendance) => attendance.checkInAt != null) ||
        status.state == AttendanceActionKind.waitingForCheckOut ||
        status.state == AttendanceActionKind.checkOutAvailable ||
        status.state == AttendanceActionKind.completed;
    final hasCheckOut =
        events.any((event) => event.label == 'Check-out') ||
        status.state == AttendanceActionKind.completed;
    final showPendingCheckIn =
        !hasCheckIn &&
        status.state != AttendanceActionKind.notScheduled &&
        status.state != AttendanceActionKind.absent &&
        status.state != AttendanceActionKind.incomplete &&
        status.state != AttendanceActionKind.unavailable &&
        status.state != AttendanceActionKind.checkOutAvailable;
    final showPendingCheckOut =
        hasCheckIn &&
        !hasCheckOut &&
        status.state != AttendanceActionKind.completed &&
        status.state != AttendanceActionKind.absent &&
        status.state != AttendanceActionKind.incomplete &&
        status.state != AttendanceActionKind.unavailable;

    return GawenCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GawenSectionTitle('Aktivitas hari ini'),
          const SizedBox(height: GawenSpacing.sm),
          if (message != null)
            GawenCaption('Timeline tidak dapat dimuat: $message')
          else if (status.state == AttendanceActionKind.notScheduled &&
              events.isEmpty)
            const GawenCaption('Tidak ada jadwal hari ini.')
          else if (events.isEmpty &&
              !showPendingCheckIn &&
              !showPendingCheckOut)
            const GawenCaption('Belum ada aktivitas absensi yang tercatat.')
          else ...[
            for (final event in events)
              _TimelineRow(
                label: event.label,
                value: _eventTime(event.time, today),
                completed: true,
              ),
            if (showPendingCheckIn)
              const _TimelineRow(
                label: 'Check-in',
                value: 'Belum tercatat',
                completed: false,
              ),
            if (showPendingCheckOut)
              const _TimelineRow(
                label: 'Check-out',
                value: 'Menunggu',
                completed: false,
              ),
          ],
          if (attendances.isNotEmpty) ...[
            const SizedBox(height: GawenSpacing.sm),
            GawenCaption(
              'Waktu kejadian mengikuti zona waktu perangkat. Zona waktu jadwal tidak tersedia pada data absensi.',
            ),
            const SizedBox(height: GawenSpacing.xs),
            GawenCaption(
              'Status: ${_attendanceStatusLabel(attendances.last.status)}',
            ),
          ],
        ],
      ),
    );
  }

  bool _isToday(DateTime? value, DateTime today) {
    if (value == null) return false;
    final local = value.toLocal();
    return local.year == today.year &&
        local.month == today.month &&
        local.day == today.day;
  }

  String _eventTime(DateTime value, DateTime today) {
    final local = value.toLocal();
    final time = DateFormat('HH.mm', 'id_ID').format(local);
    if (_isToday(local, today)) return time;
    return '${DateFormat('d MMM', 'id_ID').format(local)}, $time';
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.label,
    required this.value,
    required this.completed,
  });

  final String label;
  final String value;
  final bool completed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: GawenSpacing.xs),
    child: Row(
      children: [
        Icon(
          completed
              ? CupertinoIcons.checkmark_circle_fill
              : CupertinoIcons.clock,
          size: 18,
          color: completed ? GawenColors.primary : GawenColors.muted,
        ),
        const SizedBox(width: GawenSpacing.sm),
        Expanded(child: GawenBodyText(label)),
        GawenCaption(value),
      ],
    ),
  );
}

String _attendanceStatusLabel(AttendanceStatus status) => switch (status) {
  AttendanceStatus.present => 'Tepat Waktu',
  AttendanceStatus.late => 'Terlambat',
  AttendanceStatus.absent => 'Tidak Hadir',
  AttendanceStatus.incomplete => 'Tidak Lengkap',
};

class _ActionArea extends StatelessWidget {
  const _ActionArea({required this.status, required this.activeAttendanceId});
  final AttendanceStatusEntity status;
  final String? activeAttendanceId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      action.AttendanceActionBloc,
      action.AttendanceActionState
    >(
      builder: (context, actionState) {
        if (actionState.status == action.AttendanceActionStatus.success) {
          return GawenCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const GawenSectionTitle('Absensi berhasil'),
                const SizedBox(height: GawenSpacing.sm),
                GawenCaption(
                  actionState.attendance?.status == AttendanceStatus.late
                      ? 'Absensi tercatat dengan status Terlambat.'
                      : 'Absensi telah tercatat oleh server.',
                ),
              ],
            ),
          );
        }
        if (actionState.status == action.AttendanceActionStatus.preview &&
            actionState.location != null &&
            actionState.photoPath != null) {
          return GawenCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const GawenSectionTitle('Konfirmasi selfie'),
                const SizedBox(height: GawenSpacing.md),
                ClipRRect(
                  borderRadius: BorderRadius.circular(GawenRadius.md),
                  child: Image.file(
                    File(actionState.photoPath!),
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: GawenSpacing.sm),
                GawenCaption(
                  'GPS akurasi ${actionState.location!.accuracy.toStringAsFixed(1)} m',
                ),
                const SizedBox(height: GawenSpacing.lg),
                GawenPrimaryButton(
                  label: status.canCheckIn
                      ? 'Konfirmasi Check-in'
                      : 'Konfirmasi Check-out',
                  isLoading:
                      actionState.status ==
                      action.AttendanceActionStatus.submitting,
                  onPressed:
                      actionState.status ==
                          action.AttendanceActionStatus.submitting
                      ? null
                      : () {
                          if (status.canCheckIn) {
                            context.read<action.AttendanceActionBloc>().add(
                              action.AttendanceConfirmCheckIn(
                                status.assignmentId!,
                              ),
                            );
                          } else if (status.canCheckOut &&
                              activeAttendanceId != null) {
                            context.read<action.AttendanceActionBloc>().add(
                              action.AttendanceConfirmCheckOut(
                                activeAttendanceId!,
                              ),
                            );
                          }
                        },
                ),
                const SizedBox(height: GawenSpacing.sm),
                GawenOutlinedButton(
                  label: 'Ambil ulang',
                  onPressed: () => context
                      .read<action.AttendanceActionBloc>()
                      .add(const action.AttendanceActionReset()),
                ),
              ],
            ),
          );
        }
        if (actionState.status == action.AttendanceActionStatus.failure &&
            actionState.message != null) {
          final canRetry =
              status.canCheckIn ||
              (status.canCheckOut && activeAttendanceId != null);
          return GawenCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GawenSectionTitle(
                  'Tidak dapat melanjutkan',
                  style: const TextStyle(color: GawenColors.error),
                ),
                const SizedBox(height: GawenSpacing.sm),
                GawenCaption(actionState.message!),
                if (canRetry) ...[
                  const SizedBox(height: GawenSpacing.sm),
                  GawenOutlinedButton(
                    label: 'Coba lagi',
                    onPressed: () {
                      final bloc = context.read<action.AttendanceActionBloc>();
                      if (status.canCheckIn) {
                        bloc.add(
                          action.AttendancePrepareCheckIn(status.assignmentId!),
                        );
                      } else {
                        bloc.add(
                          action.AttendancePrepareCheckOut(activeAttendanceId!),
                        );
                      }
                    },
                  ),
                ],
              ],
            ),
          );
        }
        if (status.canCheckIn ||
            (status.canCheckOut && activeAttendanceId != null)) {
          final isCheckIn = status.canCheckIn;
          return GawenPrimaryButton(
            label: isCheckIn ? 'Check-in' : 'Check-out',
            icon: isCheckIn
                ? CupertinoIcons.arrow_down_circle
                : CupertinoIcons.arrow_up_circle,
            isLoading: actionState.isSubmitting,
            enabled: !actionState.isSubmitting,
            onPressed: actionState.isSubmitting
                ? null
                : () {
                    if (isCheckIn) {
                      context.read<action.AttendanceActionBloc>().add(
                        action.AttendancePrepareCheckIn(status.assignmentId!),
                      );
                    } else {
                      context.read<action.AttendanceActionBloc>().add(
                        action.AttendancePrepareCheckOut(activeAttendanceId!),
                      );
                    }
                  },
          );
        }
        if (status.canCheckOut && activeAttendanceId == null) {
          return GawenCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const GawenSectionTitle('Data check-out belum tersedia'),
                const SizedBox(height: GawenSpacing.sm),
                const GawenCaption(
                  'Catatan check-in aktif belum dapat dipastikan dari riwayat. Segarkan status sebelum mencoba lagi.',
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
