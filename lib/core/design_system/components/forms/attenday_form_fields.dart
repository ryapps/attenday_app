import 'package:material_ui/material_ui.dart';

import '../../tokens/app_dimensions.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

enum AttendayInputSize { standard, large }

class AttendayTextInput extends StatelessWidget {
  const AttendayTextInput({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixPressed,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.size = AttendayInputSize.standard,
    this.enabled = true,
    this.obscureText = false,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixPressed;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final AttendayInputSize size;
  final bool enabled;
  final bool obscureText;
  final TextCapitalization textCapitalization;
  final int? maxLength;
  final int maxLines;

  @override
  Widget build(BuildContext context) => _FieldShell(
    label: label,
    helperText: errorText == null ? helperText : null,
    child: TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      onChanged: onChanged,
      enabled: enabled,
      obscureText: obscureText,
      textCapitalization: textCapitalization,
      maxLength: maxLength,
      maxLines: maxLines,
      style: AppTypography.bodyMedium,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, size: AppDimensions.inputIconSize),
        suffixIcon: suffixIcon == null
            ? null
            : IconButton(
                onPressed: enabled ? onSuffixPressed : null,
                icon: Icon(suffixIcon, size: AppDimensions.inputIconSize),
              ),
        errorText: errorText,
        counterText: '',
        constraints: BoxConstraints(minHeight: _inputHeight),
      ),
    ),
  );

  double get _inputHeight => switch (size) {
    AttendayInputSize.standard => AppDimensions.inputStandardHeight,
    AttendayInputSize.large => AppDimensions.inputLargeHeight,
  };
}

class AttendayPasswordInput extends StatefulWidget {
  const AttendayPasswordInput({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.validator,
    this.onChanged,
    this.size = AttendayInputSize.standard,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final AttendayInputSize size;
  final bool enabled;

  @override
  State<AttendayPasswordInput> createState() => _AttendayPasswordInputState();
}

class _AttendayPasswordInputState extends State<AttendayPasswordInput> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) => AttendayTextInput(
    controller: widget.controller,
    label: widget.label,
    hint: widget.hint,
    validator: widget.validator,
    onChanged: widget.onChanged,
    size: widget.size,
    enabled: widget.enabled,
    obscureText: _obscured,
    suffixIcon: _obscured
        ? Icons.visibility_outlined
        : Icons.visibility_off_outlined,
    onSuffixPressed: () => setState(() => _obscured = !_obscured),
  );
}

class AttendaySearchInput extends StatelessWidget {
  const AttendaySearchInput({
    super.key,
    required this.controller,
    this.hint = 'Cari',
    this.onChanged,
    this.onSubmitted,
    this.size = AttendayInputSize.standard,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final AttendayInputSize size;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, child) => TextField(
          controller: controller,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          style: AppTypography.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: const Icon(
              Icons.search,
              size: AppDimensions.inputIconSize,
            ),
            constraints: BoxConstraints(
              minHeight: size == AttendayInputSize.large
                  ? AppDimensions.inputLargeHeight
                  : AppDimensions.inputStandardHeight,
            ),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Hapus pencarian',
                    onPressed: () {
                      controller.clear();
                      onChanged?.call('');
                    },
                    icon: const Icon(
                      Icons.close,
                      size: AppDimensions.inputIconSize,
                    ),
                  ),
          ),
        ),
      );
}

class AttendayDropdown<T> extends StatelessWidget {
  const AttendayDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.label,
    this.hint,
    this.validator,
    this.size = AttendayInputSize.standard,
    this.enabled = true,
  });

  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final String? hint;
  final String? Function(T?)? validator;
  final AttendayInputSize size;
  final bool enabled;

  @override
  Widget build(BuildContext context) => _FieldShell(
    label: label,
    child: DropdownButtonFormField<T>(
      initialValue: value,
      items: items,
      onChanged: enabled ? onChanged : null,
      validator: validator,
      style: AppTypography.bodyMedium,
      decoration: InputDecoration(
        hintText: hint,
        constraints: BoxConstraints(
          minHeight: size == AttendayInputSize.large
              ? AppDimensions.inputLargeHeight
              : AppDimensions.inputStandardHeight,
        ),
      ),
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
    ),
  );
}

class AttendayCheckbox extends StatelessWidget {
  const AttendayCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.subtitle,
  });

  final bool value;
  final ValueChanged<bool?>? onChanged;
  final String label;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    value: value,
    onChanged: onChanged,
    title: Text(label, style: AppTypography.bodyMedium),
    subtitle: subtitle == null
        ? null
        : Text(subtitle!, style: AppTypography.bodySmall),
    controlAffinity: ListTileControlAffinity.leading,
    contentPadding: EdgeInsets.zero,
  );
}

class AttendayRadioOption<T> {
  const AttendayRadioOption({required this.value, required this.label});

  final T value;
  final String label;
}

class AttendayRadioGroup<T> extends StatelessWidget {
  const AttendayRadioGroup({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T? value;
  final List<AttendayRadioOption<T>> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      RadioGroup<T>(
        groupValue: value,
        onChanged: onChanged,
        child: Column(
          children: [
            for (final option in options)
              RadioListTile<T>(
                value: option.value,
                title: Text(option.label, style: AppTypography.bodyMedium),
                contentPadding: EdgeInsets.zero,
              ),
          ],
        ),
      ),
    ],
  );
}

class AttendaySwitch extends StatelessWidget {
  const AttendaySwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.subtitle,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    value: value,
    onChanged: onChanged,
    title: Text(label, style: AppTypography.bodyMedium),
    subtitle: subtitle == null
        ? null
        : Text(subtitle!, style: AppTypography.bodySmall),
    contentPadding: EdgeInsets.zero,
  );
}

class _FieldShell extends StatelessWidget {
  const _FieldShell({required this.child, this.label, this.helperText});

  final Widget child;
  final String? label;
  final String? helperText;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label != null) ...[
        Text(label!, style: AppTypography.labelLarge),
        const SizedBox(height: AppSpacing.inputLabelGap),
      ],
      child,
      if (helperText != null)
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.inputHelperGap,
            left: AppSpacing.space1,
          ),
          child: Text(helperText!, style: AppTypography.bodySmall),
        ),
    ],
  );
}
