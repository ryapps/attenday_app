import 'package:material_ui/material_ui.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_radius.dart';
import '../design_system/tokens/app_typography.dart';
import '../theme/app_theme.dart';

class GawenFilterChip extends StatelessWidget {
  const GawenFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    showCheckmark: false,
    selectedColor: GawenColors.primary,
    backgroundColor: AppColors.background,
    labelPadding: const EdgeInsets.symmetric(horizontal: GawenSpacing.xs),
    padding: const EdgeInsets.symmetric(
      horizontal: GawenSpacing.sm,
      vertical: GawenSpacing.xs,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.full),
      side: BorderSide(
        color: selected ? GawenColors.primary : GawenColors.border,
      ),
    ),
    labelStyle: TextStyle(
      color: selected ? AppColors.background : GawenColors.text,
      fontWeight: AppTypography.labelMedium.fontWeight,
      fontSize: AppTypography.labelMedium.fontSize,
    ),
    onSelected: onSelected,
  );
}
