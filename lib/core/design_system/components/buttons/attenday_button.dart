import 'package:material_ui/material_ui.dart';

import '../../theme/app_component_themes.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_dimensions.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';

enum AttendayButtonVariant { primary, secondary, outlined, text, danger }

enum AttendayButtonSize { standard, large, compact }

class AttendayButton extends StatelessWidget {
  const AttendayButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AttendayButtonVariant.primary,
    this.size = AttendayButtonSize.standard,
    this.icon,
    this.isLoading = false,
    this.enabled = true,
    this.fullWidth = false,
    this.height,
    this.borderRadius = AppRadius.md,
    this.foregroundColor,
    this.backgroundColor,
    this.borderColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final AttendayButtonVariant variant;
  final AttendayButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool enabled;
  final bool fullWidth;
  final double? height;
  final double borderRadius;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final action = enabled && !isLoading ? onPressed : null;
    final child = isLoading
        ? SizedBox.square(
            dimension: AppDimensions.buttonIconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _foregroundColor,
            ),
          )
        : icon == null
        ? Text(label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: AppDimensions.buttonIconSize),
              const SizedBox(width: AppSpacing.iconTextGap),
              Text(label),
            ],
          );

    final buttonStyle = AppComponentThemes.buttonStyle(
      foreground: _foregroundColor,
      background: backgroundColor ?? _backgroundColor,
      borderColor:
          borderColor ??
          (variant == AttendayButtonVariant.outlined ? AppColors.border : null),
      height: _height,
      horizontalPadding: _horizontalPadding,
      verticalPadding: _verticalPadding,
      borderRadius: borderRadius,
    );

    final Widget button = switch (variant) {
      AttendayButtonVariant.primary ||
      AttendayButtonVariant.secondary ||
      AttendayButtonVariant.danger => FilledButton(
        onPressed: action,
        style: buttonStyle,
        child: child,
      ),
      AttendayButtonVariant.outlined => OutlinedButton(
        onPressed: action,
        style: buttonStyle,
        child: child,
      ),
      AttendayButtonVariant.text => TextButton(
        onPressed: action,
        style: buttonStyle,
        child: child,
      ),
    };

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }

  Color get _foregroundColor =>
      foregroundColor ??
      switch (variant) {
        AttendayButtonVariant.primary => AppColors.background,
        AttendayButtonVariant.secondary => AppColors.darkPrimary,
        AttendayButtonVariant.outlined ||
        AttendayButtonVariant.text => AppColors.primary,
        AttendayButtonVariant.danger => AppColors.background,
      };

  Color get _backgroundColor => switch (variant) {
    AttendayButtonVariant.primary => AppColors.primary,
    AttendayButtonVariant.secondary => AppColors.primaryContainer,
    AttendayButtonVariant.outlined => AppColors.background,
    AttendayButtonVariant.text => Colors.transparent,
    AttendayButtonVariant.danger => AppColors.error,
  };

  double get _height =>
      height ??
      switch (size) {
        AttendayButtonSize.standard => AppDimensions.buttonStandardHeight,
        AttendayButtonSize.large => AppDimensions.buttonLargeHeight,
        AttendayButtonSize.compact => AppDimensions.buttonCompactHeight,
      };

  double get _horizontalPadding => size == AttendayButtonSize.compact
      ? AppSpacing.buttonCompactHorizontalPadding
      : switch (variant) {
          AttendayButtonVariant.primary || AttendayButtonVariant.danger =>
            AppSpacing.buttonPrimaryHorizontalPadding,
          AttendayButtonVariant.secondary ||
          AttendayButtonVariant.outlined ||
          AttendayButtonVariant.text =>
            AppSpacing.buttonSecondaryHorizontalPadding,
        };

  double get _verticalPadding => switch (size) {
    AttendayButtonSize.compact => AppSpacing.buttonCompactVerticalPadding,
    AttendayButtonSize.large => AppSpacing.buttonPrimaryVerticalPadding,
    AttendayButtonSize.standard => switch (variant) {
      AttendayButtonVariant.primary ||
      AttendayButtonVariant.danger => AppSpacing.buttonPrimaryVerticalPadding,
      AttendayButtonVariant.secondary ||
      AttendayButtonVariant.outlined ||
      AttendayButtonVariant.text => AppSpacing.buttonSecondaryVerticalPadding,
    },
  };
}

class AttendayIconButton extends StatelessWidget {
  const AttendayIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: tooltip,
    padding: const EdgeInsets.all(AppSpacing.iconButtonPadding),
    constraints: const BoxConstraints(),
    style: IconButton.styleFrom(
      foregroundColor: color ?? AppColors.textPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    icon: Icon(icon, size: AppDimensions.buttonIconSize),
  );
}
