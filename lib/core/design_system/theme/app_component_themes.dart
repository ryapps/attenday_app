import 'package:material_ui/material_ui.dart';

import '../tokens/app_borders.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_dimensions.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

abstract final class AppComponentThemes {
  static final filledButton = FilledButtonThemeData(
    style: buttonStyle(
      foreground: AppColors.background,
      background: AppColors.primary,
      height: AppDimensions.buttonStandardHeight,
      horizontalPadding: AppSpacing.buttonPrimaryHorizontalPadding,
      verticalPadding: AppSpacing.buttonPrimaryVerticalPadding,
    ),
  );

  static final outlinedButton = OutlinedButtonThemeData(
    style: buttonStyle(
      foreground: AppColors.primary,
      background: AppColors.background,
      borderColor: AppColors.border,
      height: AppDimensions.buttonStandardHeight,
      horizontalPadding: AppSpacing.buttonSecondaryHorizontalPadding,
      verticalPadding: AppSpacing.buttonSecondaryVerticalPadding,
    ),
  );

  static final textButton = TextButtonThemeData(
    style: buttonStyle(
      foreground: AppColors.primary,
      background: Colors.transparent,
      height: AppDimensions.buttonStandardHeight,
      horizontalPadding: AppSpacing.buttonSecondaryHorizontalPadding,
      verticalPadding: AppSpacing.buttonSecondaryVerticalPadding,
    ),
  );

  static final inputDecoration = InputDecorationTheme(
    filled: true,
    fillColor: AppColors.background,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.inputHorizontalPadding,
      vertical: AppSpacing.inputVerticalPadding,
    ),
    hintStyle: AppTypography.bodyMedium.copyWith(
      color: AppColors.textSecondary,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: AppBorders.standard,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: AppBorders.standard,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: AppBorders.focused,
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: AppBorders.error,
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: AppBorders.focused.copyWith(color: AppColors.error),
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: AppBorders.disabled,
    ),
    constraints: const BoxConstraints(
      minHeight: AppDimensions.inputStandardHeight,
    ),
  );

  static final navigationBar = NavigationBarThemeData(
    height: AppDimensions.bottomNavigationHeight,
    backgroundColor: AppColors.background,
    indicatorColor: AppColors.primaryContainer,
    iconTheme: const WidgetStatePropertyAll(
      IconThemeData(size: AppDimensions.bottomNavigationIconSize),
    ),
    labelTextStyle: const WidgetStatePropertyAll(
      TextStyle(
        fontFamily: AppTypography.fontFamily,
        fontSize: AppDimensions.bottomNavigationLabelSize,
        fontWeight: FontWeight.w600,
      ),
    ),
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
  );

  static ButtonStyle buttonStyle({
    required Color foreground,
    required Color background,
    Color? borderColor,
    required double height,
    required double horizontalPadding,
    required double verticalPadding,
    double borderRadius = AppRadius.md,
  }) => ButtonStyle(
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? AppColors.textSecondary
          : foreground,
    ),
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? AppColors.surface
          : background,
    ),
    overlayColor: WidgetStatePropertyAll(foreground.withValues(alpha: 0.08)),
    minimumSize: WidgetStatePropertyAll(
      Size(AppDimensions.buttonMinWidth, height),
    ),
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
    ),
    textStyle: const WidgetStatePropertyAll(AppTypography.button),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: borderColor == null
            ? BorderSide.none
            : BorderSide(color: borderColor, width: AppBorders.standardWidth),
      ),
    ),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );
}
