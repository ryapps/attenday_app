import 'package:material_ui/material_ui.dart';

import '../badges/attenday_status_badge.dart';
import '../cards/attenday_surfaces.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_dimensions.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

enum AttendayAvatarSize { xs, sm, md, lg, xl, xxl }

class AttendayAvatar extends StatelessWidget {
  const AttendayAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = AttendayAvatarSize.md,
  });

  final String name;
  final ImageProvider<Object>? image;
  final AttendayAvatarSize size;

  @override
  Widget build(BuildContext context) {
    final dimension = switch (size) {
      AttendayAvatarSize.xs => AppDimensions.avatarXs,
      AttendayAvatarSize.sm => AppDimensions.avatarSm,
      AttendayAvatarSize.md => AppDimensions.avatarMd,
      AttendayAvatarSize.lg => AppDimensions.avatarLg,
      AttendayAvatarSize.xl => AppDimensions.avatarXl,
      AttendayAvatarSize.xxl => AppDimensions.avatarXxl,
    };
    return CircleAvatar(
      radius: dimension / 2,
      backgroundColor: AppColors.primaryContainer,
      foregroundImage: image,
      child: image == null
          ? Text(
              _initials,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.primary,
                fontSize: dimension * 0.28,
              ),
            )
          : null,
    );
  }

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2);
    final initials = parts
        .map((part) => part.characters.first.toUpperCase())
        .join();
    return initials.isEmpty ? '?' : initials;
  }
}

class AttendayEmployeeListItem extends StatelessWidget {
  const AttendayEmployeeListItem({
    super.key,
    required this.name,
    required this.role,
    this.image,
    this.status,
    this.onTap,
    this.trailing,
  });

  final String name;
  final String role;
  final ImageProvider<Object>? image;
  final AttendayStatusBadge? status;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppRadius.lg),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.listHorizontalPadding,
        vertical: AppSpacing.listVerticalPadding,
      ),
      child: Row(
        children: [
          AttendayAvatar(name: name, image: image),
          const SizedBox(width: AppSpacing.listItemGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTypography.titleSmall),
                const SizedBox(height: AppSpacing.space1),
                Text(
                  role,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          ?status,
          ?trailing,
        ],
      ),
    ),
  );
}

class AttendayScheduleItem extends StatelessWidget {
  const AttendayScheduleItem({
    super.key,
    required this.title,
    required this.date,
    required this.time,
    this.location,
    this.statusLabel,
    this.statusTone = AttendayStatusTone.primary,
    this.onTap,
  });

  final String title;
  final String date;
  final String time;
  final String? location;
  final String? statusLabel;
  final AttendayStatusTone statusTone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AttendayCard(
    onTap: onTap,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 4,
          constraints: const BoxConstraints(minHeight: 56),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppRadius.xs),
          ),
        ),
        const SizedBox(width: AppSpacing.cardContentGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(title, style: AppTypography.titleSmall)),
                  if (statusLabel != null)
                    AttendayStatusBadge(label: statusLabel!, tone: statusTone),
                ],
              ),
              const SizedBox(height: AppSpacing.space1),
              Text(
                '$date · $time',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (location != null) ...[
                const SizedBox(height: AppSpacing.space1),
                Text(
                  location!,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

enum AttendayAttendanceStatus { present, late, absent, pending }

class AttendayAttendanceIndicator extends StatelessWidget {
  const AttendayAttendanceIndicator({
    super.key,
    required this.status,
    this.label,
  });

  final AttendayAttendanceStatus status;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final (defaultLabel, tone, icon) = switch (status) {
      AttendayAttendanceStatus.present => (
        'Hadir',
        AttendayStatusTone.success,
        Icons.check_circle,
      ),
      AttendayAttendanceStatus.late => (
        'Terlambat',
        AttendayStatusTone.warning,
        Icons.schedule,
      ),
      AttendayAttendanceStatus.absent => (
        'Tidak hadir',
        AttendayStatusTone.error,
        Icons.cancel_outlined,
      ),
      AttendayAttendanceStatus.pending => (
        'Belum absen',
        AttendayStatusTone.neutral,
        Icons.radio_button_unchecked,
      ),
    };
    return AttendayStatusBadge(
      label: label ?? defaultLabel,
      tone: tone,
      icon: icon,
    );
  }
}

enum AttendayTaskStatus { todo, inProgress, completed, overdue }

class AttendayTaskStatusIndicator extends StatelessWidget {
  const AttendayTaskStatusIndicator({super.key, required this.status});

  final AttendayTaskStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, tone) = switch (status) {
      AttendayTaskStatus.todo => ('Belum dimulai', AttendayStatusTone.neutral),
      AttendayTaskStatus.inProgress => (
        'Sedang dikerjakan',
        AttendayStatusTone.primary,
      ),
      AttendayTaskStatus.completed => ('Selesai', AttendayStatusTone.success),
      AttendayTaskStatus.overdue => ('Terlambat', AttendayStatusTone.error),
    };
    return AttendayStatusBadge(label: label, tone: tone);
  }
}
