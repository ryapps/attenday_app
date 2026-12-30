import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../tokens/app_colors.dart';
import '../../tokens/app_dimensions.dart';
import '../../tokens/app_radius.dart';
import '../../tokens/app_spacing.dart';
import '../../tokens/app_typography.dart';

class AttendayTextField extends StatefulWidget {
  const AttendayTextField({
    super.key,
    required this.label,
    this.hintText,
    this.helperText,
    this.messageTextColor,
    this.errorText,
    this.successMessage,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixPressed,
    this.isPassword = false,
    this.enabled = true,
    this.readOnly = false,
    this.keyboardType,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.maxLength,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.onSubmitted,
    this.autovalidateMode,
    this.autofocus = false,
  });

  final String label;
  final String? hintText;
  final String? helperText;
  final Color? messageTextColor;
  final String? errorText;
  final String? successMessage;
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixPressed;
  final bool isPassword;
  final bool enabled;
  final bool readOnly;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final int? maxLength;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final AutovalidateMode? autovalidateMode;
  final bool autofocus;

  @override
  State<AttendayTextField> createState() => _AttendayTextFieldState();
}

class _AttendayTextFieldState extends State<AttendayTextField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  late bool _ownsController;
  late bool _ownsFocusNode;
  late bool _hasFocus;
  FormFieldState<String>? _formFieldState;
  bool _passwordVisible = false;

  @override
  void initState() {
    super.initState();
    _attachController(widget.controller, widget.initialValue);
    _attachFocusNode(widget.focusNode);
  }

  @override
  void didUpdateWidget(covariant AttendayTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _detachController();
      _attachController(widget.controller, widget.initialValue);
      _handleControllerChanged();
    } else if (_ownsController &&
        oldWidget.initialValue != widget.initialValue &&
        _controller.text != widget.initialValue) {
      _controller.value = TextEditingValue(
        text: widget.initialValue ?? '',
        selection: TextSelection.collapsed(
          offset: widget.initialValue?.length ?? 0,
        ),
      );
    }

    if (oldWidget.focusNode != widget.focusNode) {
      _detachFocusNode();
      _attachFocusNode(widget.focusNode);
    }
    if (oldWidget.isPassword != widget.isPassword && !widget.isPassword) {
      _passwordVisible = false;
    }
  }

  @override
  void dispose() {
    _detachController();
    _detachFocusNode();
    super.dispose();
  }

  void _attachController(
    TextEditingController? controller,
    String? initialValue,
  ) {
    _ownsController = controller == null;
    _controller = controller ?? TextEditingController(text: initialValue);
    _controller.addListener(_handleControllerChanged);
  }

  void _detachController() {
    _controller.removeListener(_handleControllerChanged);
    if (_ownsController) _controller.dispose();
  }

  void _attachFocusNode(FocusNode? focusNode) {
    _ownsFocusNode = focusNode == null;
    _focusNode = focusNode ?? FocusNode();
    _hasFocus = _focusNode.hasFocus;
    _focusNode.addListener(_handleFocusChanged);
  }

  void _detachFocusNode() {
    _focusNode.removeListener(_handleFocusChanged);
    if (_ownsFocusNode) _focusNode.dispose();
  }

  void _handleControllerChanged() {
    final field = _formFieldState;
    if (field != null && field.value != _controller.text) {
      field.didChange(_controller.text);
    }
  }

  void _handleFocusChanged() {
    final hasFocus = _focusNode.hasFocus;
    if (hasFocus == _hasFocus) return;
    setState(() => _hasFocus = hasFocus);
  }

  void _togglePasswordVisibility() {
    if (!widget.enabled) return;
    setState(() => _passwordVisible = !_passwordVisible);
  }

  @override
  Widget build(BuildContext context) => FormField<String>(
    initialValue: _controller.text,
    validator: widget.validator,
    onSaved: widget.onSaved,
    autovalidateMode: widget.autovalidateMode,
    builder: (field) {
      _formFieldState = field;
      final disabled = !widget.enabled;
      final externalError = widget.errorText;
      final errorMessage = externalError != null && externalError.isNotEmpty
          ? externalError
          : field.errorText;
      final hasError =
          !disabled && errorMessage != null && errorMessage.isNotEmpty;
      final successMessage = widget.successMessage;
      final hasSuccess =
          !disabled &&
          !hasError &&
          successMessage != null &&
          successMessage.isNotEmpty;
      final showFocusIndicator =
          !disabled && !hasError && !hasSuccess && _hasFocus;
      final indicatorColor = hasError
          ? AppColors.error
          : showFocusIndicator
          ? AppColors.primary
          : null;
      final message = disabled
          ? null
          : hasError
          ? errorMessage
          : hasSuccess
          ? successMessage
          : widget.helperText;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: disabled
                    ? AppColors.textFieldDisabledBackground
                    : AppColors.textFieldBackground,
              ),
              child: SizedBox(
                height: AppDimensions.attendayTextFieldHeight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                        left: AppSpacing.textFieldHorizontalPadding,
                        right: AppSpacing.textFieldHorizontalPadding,
                        top: AppSpacing.textFieldTopPadding,
                      ),
                      child: Text(
                        widget.label,
                        style: AppTypography.textFieldLabel.copyWith(
                          color: disabled
                              ? AppColors.textFieldHelper
                              : AppColors.textFieldText,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.textFieldLabelGap),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space4,
                      ),
                      child: SizedBox(
                        height: AppDimensions.attendayTextFieldInputHeight,
                        child: TextField(
                          controller: _controller,
                          focusNode: _focusNode,
                          keyboardType: widget.keyboardType,
                          inputFormatters: widget.inputFormatters,
                          textCapitalization: widget.textCapitalization,
                          textInputAction: widget.textInputAction,
                          maxLength: widget.maxLength,
                          enabled: widget.enabled,
                          readOnly: widget.readOnly,
                          autofocus: widget.autofocus,
                          obscureText: widget.isPassword && !_passwordVisible,
                          onChanged: (value) {
                            widget.onChanged?.call(value);
                          },
                          onSubmitted: widget.onSubmitted,
                          style: AppTypography.textFieldInput.copyWith(
                            color: disabled
                                ? AppColors.textFieldHelper
                                : AppColors.textFieldText,
                          ),
                          textAlignVertical: TextAlignVertical.center,
                          decoration: InputDecoration(
                            hintText: widget.hintText,
                            hintStyle: AppTypography.textFieldInput.copyWith(
                              color: AppColors.textFieldPlaceholder,
                            ),
                            prefixIcon: widget.prefixIcon == null
                                ? null
                                : Icon(
                                    widget.prefixIcon,
                                    size: AppDimensions.inputIconSize,
                                    color: AppColors.textFieldHelper,
                                  ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: AppDimensions.iconMd,
                              minHeight: AppDimensions.iconMd,
                            ),
                            suffixIcon: _buildSuffixIcon(),
                            suffixIconConstraints: const BoxConstraints(
                              minWidth: AppDimensions.iconMd,
                              minHeight: AppDimensions.iconMd,
                            ),
                            filled: true,
                            fillColor: disabled
                                ? AppColors.textFieldDisabledBackground
                                : AppColors.textFieldBackground,
                            isDense: true,
                            isCollapsed: true,
                            contentPadding: EdgeInsets.zero,
                            constraints: const BoxConstraints.tightFor(
                              height:
                                  AppDimensions.attendayTextFieldInputHeight,
                            ),
                            counterText: '',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.space1),
                    if (indicatorColor != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.textFieldHorizontalPadding,
                        ),
                        child: ColoredBox(
                          color: indicatorColor,
                          child: const SizedBox(
                            height:
                                AppDimensions.attendayTextFieldIndicatorHeight,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.textFieldMessageGap),
            _buildMessage(message, isError: hasError, isSuccess: hasSuccess),
          ],
        ],
      );
    },
  );

  Widget? _buildSuffixIcon() {
    if (widget.isPassword) {
      return IconButton(
        tooltip: _passwordVisible
            ? 'Sembunyikan password'
            : 'Tampilkan password',
        onPressed: widget.enabled ? _togglePasswordVisibility : null,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(
          width: AppDimensions.iconMd,
          height: AppDimensions.attendayTextFieldInputHeight,
        ),
        visualDensity: VisualDensity.compact,
        icon: Icon(
          _passwordVisible
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          size: AppDimensions.inputIconSize,
          color: AppColors.textFieldHelper,
        ),
      );
    }
    final suffixIcon = widget.suffixIcon;
    if (suffixIcon == null) return null;
    return IconButton(
      tooltip: widget.enabled ? null : 'Tidak tersedia',
      onPressed: widget.enabled ? widget.onSuffixPressed : null,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(
        width: AppDimensions.iconMd,
        height: AppDimensions.attendayTextFieldInputHeight,
      ),
      visualDensity: VisualDensity.compact,
      icon: Icon(
        suffixIcon,
        size: AppDimensions.inputIconSize,
        color: AppColors.textFieldHelper,
      ),
    );
  }

  Widget _buildMessage(
    String message, {
    required bool isError,
    required bool isSuccess,
  }) {
    final style = AppTypography.textFieldHelper.copyWith(
      color:
          widget.messageTextColor ??
          (isError
              ? AppColors.error
              : isSuccess
              ? AppColors.textFieldText
              : AppColors.textFieldHelper),
    );
    if (!isSuccess) return Text(message, style: style);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
            ),
            child: const SizedBox(
              width: AppDimensions.attendayTextFieldSuccessIndicatorSize,
              height: AppDimensions.attendayTextFieldSuccessIndicatorSize,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.space2),
        Expanded(child: Text(message, style: style)),
      ],
    );
  }
}
