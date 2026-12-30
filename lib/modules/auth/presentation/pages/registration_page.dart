import 'package:material_ui/material_ui.dart';
import 'package:frontend/core/design_system/components/buttons/attenday_button.dart';
import 'package:frontend/core/design_system/components/forms/attenday_text_field.dart';
import 'package:frontend/core/design_system/tokens/app_colors.dart';
import 'package:frontend/core/design_system/tokens/app_radius.dart';
import 'package:frontend/core/design_system/tokens/app_spacing.dart';
import 'package:frontend/core/design_system/tokens/app_typography.dart';
import 'package:frontend/modules/auth/presentation/validators/auth_form_validators.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';

typedef RegistrationSubmitCallback =
    void Function(String name, String email, String password);

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({
    super.key,
    this.onSubmit,
    this.onTermsOfServiceTap,
    this.onPrivacyPolicyTap,
  });

  final RegistrationSubmitCallback? onSubmit;
  final VoidCallback? onTermsOfServiceTap;
  final VoidCallback? onPrivacyPolicyTap;

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _termsAccepted = false;
  bool _showTermsError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  void _submitOwner() {
    final isValid = _formKey.currentState!.validate();
    if (!isValid || !_termsAccepted) {
      setState(() => _showTermsError = !_termsAccepted);
      return;
    }

    FocusScope.of(context).unfocus();
    widget.onSubmit?.call(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text,
    );
  }

  Widget _buildOwnerRegistration(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      bottom: true,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                key: const ValueKey('registration-header'),
                height: 240,
                child: _OwnerRegistrationHeader(
                  onBack: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(AppRoutes.welcome);
                    }
                  },
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 240)
                      .clamp(0.0, double.infinity)
                      .toDouble(),
                ),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.primary, AppColors.accent],
                    ),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(60),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AttendayTextField(
                            key: const ValueKey('registration-name-field'),
                            label: 'Nama Lengkap',
                            hintText: 'Masukkan nama',
                            helperText: 'Masukkan minimal 5 karakter',
                            messageTextColor: AppColors.background,
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) =>
                                FocusScope.of(context).nextFocus(),
                            validator: (value) {
                              final name = value?.trim() ?? '';
                              if (name.isEmpty) return 'Nama wajib diisi.';
                              if (name.runes.length < 5) {
                                return 'Nama minimal 5 karakter.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.space4),
                          AttendayTextField(
                            key: const ValueKey('registration-email-field'),
                            label: 'Email',
                            hintText: 'Masukkan alamat email',
                            helperText: 'Contoh: nama@gmail.com',
                            messageTextColor: AppColors.background,
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) =>
                                FocusScope.of(context).nextFocus(),
                            validator: validateAuthEmail,
                          ),
                          const SizedBox(height: AppSpacing.space4),
                          AttendayTextField(
                            key: const ValueKey('registration-password-field'),
                            label: 'Password',
                            hintText: 'Masukkan password',
                            helperText: 'Masukkan minimal 8 karakter',
                            messageTextColor: AppColors.background,
                            controller: _passwordController,
                            isPassword: true,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) =>
                                FocusScope.of(context).nextFocus(),
                            validator: (value) {
                              final password = value ?? '';
                              if (password.isEmpty) {
                                return 'Password wajib diisi.';
                              }
                              if (password.runes.length < 8) {
                                return 'Password minimal 8 karakter.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.space4),
                          AttendayTextField(
                            key: const ValueKey(
                              'registration-confirm-password-field',
                            ),
                            label: 'Konfirmasi Password',
                            hintText: 'Masukkan kembali password',
                            helperText: 'Masukkan kembali password yang sama.',
                            messageTextColor: AppColors.background,
                            controller: _confirmationController,
                            isPassword: true,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _submitOwner(),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Masukkan kembali password.';
                              }
                              if (value != _passwordController.text) {
                                return 'Password belum sama.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.space3),
                          _RegistrationTerms(
                            accepted: _termsAccepted,
                            showError: _showTermsError,
                            onChanged: (value) => setState(() {
                              _termsAccepted = value;
                              if (value) _showTermsError = false;
                            }),
                            onTermsOfServiceTap: widget.onTermsOfServiceTap,
                            onPrivacyPolicyTap: widget.onPrivacyPolicyTap,
                          ),
                          const SizedBox(height: AppSpacing.space4),
                          SizedBox(
                            height: 50,
                            child: AttendayButton(
                              key: const ValueKey('registration-submit'),
                              label: 'Buat Akun',
                              onPressed: _submitOwner,
                              fullWidth: true,
                              height: 50,
                              borderRadius: AppRadius.xl,
                              backgroundColor: AppColors.background,
                              foregroundColor: AppColors.primary,
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.space5,
                              ),
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    'Sudah punya akun? ',
                                    style: _registrationFooterStyle,
                                  ),
                                  TextButton(
                                    key: const ValueKey('registration-login'),
                                    onPressed: () =>
                                        context.push(AppRoutes.login),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.background,
                                      padding: EdgeInsets.zero,
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      textStyle: _registrationFooterStyle
                                          .copyWith(
                                            fontWeight: FontWeight.w700,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                    ),
                                    child: const Text('Masuk'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => _buildOwnerRegistration(context);
}

const _registrationFooterStyle = TextStyle(
  fontFamily: AppTypography.fontFamily,
  fontSize: 14,
  fontWeight: FontWeight.w400,
  height: 20 / 14,
  color: AppColors.background,
);

class _OwnerRegistrationHeader extends StatelessWidget {
  const _OwnerRegistrationHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const SizedBox(height: 6),
      Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            child: Semantics(
              label: 'Kembali',
              button: true,
              child: InkWell(
                key: const ValueKey('registration-back'),
                onTap: onBack,
                borderRadius: BorderRadius.circular(double.infinity),
                child: const SizedBox(
                  width: 42,
                  height: 42,
                  child: Icon(
                    Icons.arrow_back,
                    size: 24,
                    color: AppColors.darkPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/attenday_splash_logo.png',
            width: MediaQuery.sizeOf(context).width * 0.62,
            height: 36,
            fit: BoxFit.contain,
            semanticLabel: 'Logo Attenday',
          ),
        ],
      ),
      const SizedBox(height: 27),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          height: 32,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Build your workspace.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                height: 32 / 24,
                color: AppColors.black,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SizedBox(
          width: double.infinity,
          height: 44,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Buat akun owner untuk mulai mengelola timmu bersama\nAttenday.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w400,
                height: 22 / 14,
                color: AppColors.black,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _RegistrationTerms extends StatelessWidget {
  const _RegistrationTerms({
    required this.accepted,
    required this.showError,
    required this.onChanged,
    required this.onTermsOfServiceTap,
    required this.onPrivacyPolicyTap,
  });

  final bool accepted;
  final bool showError;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onTermsOfServiceTap;
  final VoidCallback? onPrivacyPolicyTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              key: const ValueKey('registration-terms'),
              value: accepted,
              onChanged: (value) => onChanged(value ?? false),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              side: const BorderSide(color: AppColors.background, width: 1.5),
              fillColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? AppColors.background
                    : Colors.transparent,
              ),
              checkColor: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.space2),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Saya menyetujui ', style: _registrationTermsStyle),
                _LegalTextButton(
                  label: 'Terms of Service',
                  onPressed: onTermsOfServiceTap,
                ),
                Text(' dan ', style: _registrationTermsStyle),
                _LegalTextButton(
                  label: 'Privacy Policy',
                  onPressed: onPrivacyPolicyTap,
                ),
              ],
            ),
          ),
        ],
      ),
      if (showError)
        Padding(
          padding: const EdgeInsets.only(left: 32, top: AppSpacing.space1),
          child: Text(
            'Persetujuan wajib diberikan.',
            style: AppTypography.textFieldHelper.copyWith(
              color: AppColors.background,
            ),
          ),
        ),
    ],
  );
}

const _registrationTermsStyle = TextStyle(
  fontFamily: AppTypography.fontFamily,
  fontSize: 12,
  fontWeight: FontWeight.w400,
  height: 20 / 12,
  color: AppColors.background,
);

class _LegalTextButton extends StatelessWidget {
  const _LegalTextButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onPressed,
    child: Text(
      label,
      style: _registrationTermsStyle.copyWith(
        fontWeight: FontWeight.w700,
        decoration: TextDecoration.underline,
        decorationColor: AppColors.background,
      ),
    ),
  );
}
