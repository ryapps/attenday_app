import 'package:material_ui/material_ui.dart';

import '../../tokens/app_colors.dart';
import '../../tokens/app_dimensions.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

enum AttendayStatusTone { primary, success, warning, error, info, neutral }

class AttendayStatusBadge extends StatelessWidget {
  const AttendayStatusBadge({
    super.key,
    required this.label,
    this.tone = AttendayStatusTone.neutral,
    this.icon,
  });

  final String label;
  final AttendayStatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _colors;
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: AppSpacing.space1,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: AppDimensions.iconXs, color: foreground),
              const SizedBox(width: AppSpacing.space1),
            ],
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }

  (Color, Color) get _colors => switch (tone) {
    AttendayStatusTone.primary => (
      AppColors.primaryContainer,
      AppColors.primary,
    ),
    AttendayStatusTone.success => (
      AppColors.successContainer,
      AppColors.successInk,
    ),
    AttendayStatusTone.warning => (
      AppColors.warningContainer,
      AppColors.warningInk,
    ),
    AttendayStatusTone.error => (AppColors.errorContainer, AppColors.errorInk),
    AttendayStatusTone.info => (AppColors.infoContainer, AppColors.infoInk),
    AttendayStatusTone.neutral => (AppColors.surface, AppColors.textSecondary),
  };
}
