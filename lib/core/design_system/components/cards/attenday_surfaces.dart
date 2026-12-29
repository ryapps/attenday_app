import 'package:material_ui/material_ui.dart';

import '../../tokens/app_borders.dart';
import '../../tokens/app_colors.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

enum AttendayCardSize { standard, large, compact }

class AttendayCard extends StatelessWidget {
  const AttendayCard({
    super.key,
    required this.child,
    this.size = AttendayCardSize.standard,
    this.color = AppColors.background,
    this.onTap,
    this.withShadow = false,
    this.padding,
  });

  final Widget child;
  final AttendayCardSize size;
  final Color color;
  final VoidCallback? onTap;
  final bool withShadow;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding ?? EdgeInsets.all(_padding),
      child: child,
    );
    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: AppBorders.standard,
      ),
      elevation: withShadow ? 1 : 0,
      shadowColor: AppColors.textPrimary.withValues(alpha: 0.04),
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(_radius),
              child: content,
            ),
    );
  }

  double get _padding => switch (size) {
    AttendayCardSize.standard => AppSpacing.cardStandardPadding,
    AttendayCardSize.large => AppSpacing.cardLargePadding,
    AttendayCardSize.compact => AppSpacing.cardCompactPadding,
  };

  double get _radius =>
      size == AttendayCardSize.large ? AppRadius.xl : AppRadius.lg;
}

class AttendayInformationCard extends StatelessWidget {
  const AttendayInformationCard({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.info_outline,
    this.color = AppColors.info,
    this.backgroundColor = AppColors.infoContainer,
    this.action,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final Widget? action;

  @override
  Widget build(BuildContext context) => AttendayCard(
    color: backgroundColor,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: AppSpacing.cardContentGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.titleSmall),
              const SizedBox(height: AppSpacing.cardTitleGap),
              Text(
                description,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (action != null) ...[
                const SizedBox(height: AppSpacing.cardContentGap),
                action!,
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

abstract final class AttendayDialog {
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget content,
    List<Widget> actions = const [],
  }) => showDialog<T>(
    context: context,
    builder: (context) =>
        AlertDialog(title: Text(title), content: content, actions: actions),
  );
}

abstract final class AttendayBottomSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool isScrollControlled = false,
  }) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: builder,
  );
}
