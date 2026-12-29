import 'package:material_ui/material_ui.dart';

import '../design_system/theme/app_theme.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_radius.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_typography.dart';

abstract final class GawenColors {
  static const primary = AppColors.primary;
  static const primaryDark = AppColors.darkPrimary;
  static const primarySoft = AppColors.primaryContainer;
  static const successSoft = AppColors.successContainer;
  static const background = AppColors.background;
  static const text = AppColors.textPrimary;
  static const muted = AppColors.textSecondary;
  static const border = AppColors.border;
  static const warning = AppColors.warning;
  static const warningSoft = AppColors.warningContainer;
  static const toastInfo = AppColors.info;
  static const toastInfoSoft = AppColors.infoContainer;
  static const error = AppColors.error;
  static const errorSoft = AppColors.errorContainer;
  static const info = AppColors.info;
  static const infoSoft = AppColors.infoContainer;
  static const surface = AppColors.surface;
}

abstract final class GawenSpacing {
  static const xs = AppSpacing.space1;
  static const sm = AppSpacing.space2;
  static const md = AppSpacing.space3;
  static const lg = AppSpacing.space4;
  static const xl = AppSpacing.space6;
  static const xxl = AppSpacing.space8;
  static const pageHorizontal = AppSpacing.screenHorizontal;
  static const pageVertical = AppSpacing.space4;
}

abstract final class GawenRadius {
  static const sm = AppRadius.sm;
  static const md = AppRadius.md;
  static const lg = AppRadius.lg;
  static const xl = AppRadius.xl;
  static const pill = AppRadius.full;
}

abstract final class GawenTextStyles {
  static const title = AppTypography.headingMedium;
  static const sectionTitle = AppTypography.titleMedium;
  static const body = AppTypography.bodyMedium;
  static const caption = AppTypography.caption;
  static const label = AppTypography.labelLarge;
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => AttendayTheme.light;
}
