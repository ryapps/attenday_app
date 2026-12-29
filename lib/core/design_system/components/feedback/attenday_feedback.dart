import 'package:material_ui/material_ui.dart';

import '../badges/attenday_status_badge.dart';
import '../buttons/attenday_button.dart';
import '../cards/attenday_surfaces.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_dimensions.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AttendayLoading extends StatelessWidget {
  const AttendayLoading({
    super.key,
    this.label,
    this.size = AppDimensions.iconMd,
  });

  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox.square(
        dimension: size,
        child: const CircularProgressIndicator(
          strokeWidth: 2.5,
          color: AppColors.primary,
        ),
      ),
      if (label != null) ...[
        const SizedBox(height: AppSpacing.space3),
        Text(label!, style: AppTypography.bodySmall),
      ],
    ],
  );
}

class AttendayEmptyState extends StatelessWidget {
  const AttendayEmptyState({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  final String title;
  final String description;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.space6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: AppDimensions.iconXl,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSpacing.space4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.titleMedium,
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            description,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: AppSpacing.space5),
            action!,
          ],
        ],
      ),
    ),
  );
}

class AttendayErrorState extends StatelessWidget {
  const AttendayErrorState({
    super.key,
    required this.message,
    this.onRetry,
    this.retryLabel = 'Coba lagi',
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) => AttendayCard(
    color: AppColors.errorContainer,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.error_outline,
          color: AppColors.error,
          size: AppDimensions.iconStandard,
        ),
        const SizedBox(width: AppSpacing.cardContentGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.errorInk,
                ),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: AppSpacing.space3),
                AttendayButton(
                  label: retryLabel,
                  variant: AttendayButtonVariant.text,
                  size: AttendayButtonSize.compact,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class AttendaySuccessFeedback extends StatelessWidget {
  const AttendaySuccessFeedback({super.key, required this.message, this.title});

  final String message;
  final String? title;

  @override
  Widget build(BuildContext context) => AttendayCard(
    color: AppColors.successContainer,
    child: Row(
      children: [
        const Icon(Icons.check_circle_outline, color: AppColors.success),
        const SizedBox(width: AppSpacing.cardContentGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null)
                Text(
                  title!,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.successInk,
                  ),
                ),
              Text(
                message,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.successInk,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

abstract final class AttendaySnackbar {
  static void show(
    BuildContext context, {
    required String message,
    AttendayStatusTone tone = AttendayStatusTone.info,
  }) {
    final (background, foreground, icon) = switch (tone) {
      AttendayStatusTone.primary => (
        AppColors.primaryContainer,
        AppColors.darkPrimary,
        Icons.info_outline,
      ),
      AttendayStatusTone.success => (
        AppColors.successContainer,
        AppColors.successInk,
        Icons.check_circle_outline,
      ),
      AttendayStatusTone.warning => (
        AppColors.warningContainer,
        AppColors.warningInk,
        Icons.warning_amber_outlined,
      ),
      AttendayStatusTone.error => (
        AppColors.errorContainer,
        AppColors.errorInk,
        Icons.error_outline,
      ),
      AttendayStatusTone.info => (
        AppColors.infoContainer,
        AppColors.infoInk,
        Icons.info_outline,
      ),
      AttendayStatusTone.neutral => (
        AppColors.textPrimary,
        AppColors.background,
        Icons.notifications_none,
      ),
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: background,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          content: Row(
            children: [
              Icon(icon, color: foreground, size: AppDimensions.iconStandard),
              const SizedBox(width: AppSpacing.cardContentGap),
              Expanded(
                child: Text(
                  message,
                  style: AppTypography.bodyMedium.copyWith(color: foreground),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
