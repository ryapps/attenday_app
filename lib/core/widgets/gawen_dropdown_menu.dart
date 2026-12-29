import 'package:material_ui/material_ui.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_typography.dart';
import 'gawen_text.dart';

class GawenDropdownMenu<T> extends StatelessWidget {
  const GawenDropdownMenu({
    required this.label,
    required this.entries,
    required this.onSelected,
    this.initialSelection,
    this.hintText,
    this.enabled = true,
    this.leadingIcon,
    this.trailingIcon,
    this.validator,
    this.topPadding = AppSpacing.space4,
    super.key,
  });

  final String label;
  final List<DropdownMenuEntry<T>> entries;
  final ValueChanged<T?>? onSelected;
  final T? initialSelection;
  final String? hintText;
  final bool enabled;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final FormFieldValidator<T>? validator;
  final double topPadding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: topPadding),
    child: FormField<T>(
      initialValue: initialSelection,
      validator: validator,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.inputLabelGap),
            child: GawenLabel(label),
          ),
          DropdownMenu<T>(
            key: ValueKey<T?>(field.value),
            initialSelection: field.value,
            enabled: enabled,
            expandedInsets: EdgeInsets.zero,
            hintText: hintText,
            leadingIcon: leadingIcon,
            trailingIcon: trailingIcon,
            menuStyle: const MenuStyle(
              backgroundColor: WidgetStatePropertyAll(AppColors.background),
            ),
            inputDecorationTheme: Theme.of(context).inputDecorationTheme,
            enableFilter: false,
            enableSearch: false,
            requestFocusOnTap: false,
            dropdownMenuEntries: entries,
            onSelected: enabled
                ? (value) {
                    field.didChange(value);
                    onSelected?.call(value);
                  }
                : null,
          ),
          if (field.errorText != null)
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.space3,
                top: AppSpacing.inputHelperGap,
              ),
              child: Text(
                field.errorText!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontFamily: AppTypography.fontFamily,
                  fontSize: AppTypography.bodySmall.fontSize,
                  height: AppTypography.bodySmall.height,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
