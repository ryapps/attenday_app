import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/core/design_system/components/buttons/attenday_button.dart';
import 'package:frontend/core/design_system/tokens/app_colors.dart';
import 'package:frontend/core/design_system/tokens/app_radius.dart';
import 'package:frontend/core/design_system/tokens/app_typography.dart';
import 'package:frontend/core/router/route_names.dart';
import 'package:frontend/core/widgets/gawen_widgets.dart';
import 'package:frontend/modules/auth/presentation/validators/auth_form_validators.dart';
import 'package:frontend/modules/auth/presentation/validators/password_validator.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/auth_bloc.dart';
import 'login_mode.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    this.returnTo,
    this.invitationToken,
    this.initialMode = LoginMode.employee,
  });

  final String? returnTo;
  final String? invitationToken;
  final LoginMode initialMode;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();
  late LoginMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
      LoginSubmitted(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        accountType: widget.invitationToken == null
            ? _mode
            : LoginMode.employee,
      ),
    );
  }

  void _showForgotPasswordNotice() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fitur lupa password belum tersedia.')),
    );
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<AuthBloc, AuthState>(
    listenWhen: (previous, current) =>
        previous.status != current.status &&
        (current.status == AuthStatus.authenticated ||
            current.status == AuthStatus.failure),
    listener: (context, state) {
      if (state.status == AuthStatus.failure) {
        GawenToast.error(
          context,
          message: state.message ?? 'Tidak dapat masuk. Silakan coba lagi.',
        );
        return;
      }
      if (widget.invitationToken != null) {
        context.go(AppRoutes.invitation, extra: widget.invitationToken);
      } else {
        final destination = switch (state.membershipAccess) {
          MembershipAccess.none => AppRoutes.join,
          MembershipAccess.pending => AppRoutes.pending,
          MembershipAccess.active =>
            safeAuthReturnPath(widget.returnTo) ?? AppRoutes.home,
        };
        context.go(destination);
      }
    },
    builder: (context, state) {
      final loading = state.status == AuthStatus.loading;
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelHeight = math.max(608.0, constraints.maxHeight - 268);
              return SingleChildScrollView(
                child: Column(
                  children: [
                    _LoginHeader(
                      onBack: () => widget.invitationToken == null
                          ? context.go(AppRoutes.welcome)
                          : context.go(
                              AppRoutes.invitation,
                              extra: widget.invitationToken,
                            ),
                    ),
                    SizedBox(
                      height: panelHeight,
                      child: _LoginPanel(
                        formKey: _formKey,
                        emailController: _emailController,
                        passwordController: _passwordController,
                        passwordFocusNode: _passwordFocusNode,
                        loading: loading,
                        onSubmit: _submit,
                        onForgotPassword: _showForgotPasswordNotice,
                        onSignUp: widget.invitationToken == null
                            ? () => context.push(AppRoutes.ownerRegistration)
                            : null,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
    },
  );
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 240,
    width: double.infinity,
    child: Column(
      children: [
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Semantics(
              label: 'Kembali',
              button: true,
              child: Material(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  key: const ValueKey('login-back'),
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
                'Good to see you again.',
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
                'Masuk ke akunmu untuk melanjutkan aktivitas di\nAttenday.',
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
    ),
  );
}

class _LoginPanel extends StatelessWidget {
  const _LoginPanel({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.passwordFocusNode,
    required this.loading,
    required this.onSubmit,
    required this.onForgotPassword,
    this.onSignUp,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final FocusNode passwordFocusNode;
  final bool loading;
  final VoidCallback onSubmit;
  final VoidCallback onForgotPassword;
  final VoidCallback? onSignUp;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.primary, AppColors.accent],
      ),
      borderRadius: BorderRadius.vertical(top: Radius.circular(60)),
    ),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 32),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AttendayTextField(
              key: const ValueKey('login-email-field'),
              label: 'Email',
              hintText: 'Masukkan alamat email',
              helperText: 'Contoh: nama@gmail.com',
              messageTextColor: AppColors.background,
              controller: emailController,
              keyboardType: TextInputType.emailAddress,

              textInputAction: TextInputAction.next,
              validator: validateAuthEmail,
              onSubmitted: (_) => FocusScope.of(context).nextFocus(),
            ),
            const SizedBox(height: 10),
            AttendayTextField(
              key: const ValueKey('login-password-field'),
              label: 'Password',
              hintText: 'Masukkan password',
              helperText: 'Masukkan minimal 8 karakter',
              messageTextColor: AppColors.background,
              controller: passwordController,
              focusNode: passwordFocusNode,
              textInputAction: TextInputAction.done,
              isPassword: true,
              onSubmitted: (_) => onSubmit(),
              validator: (value) =>
                  PasswordValidator.validateAuthPassword(password: value),
            ),
            const SizedBox(height: 5),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const ValueKey('login-forgot-password'),
                onPressed: loading ? null : onForgotPassword,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.background,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 20),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 20 / 14,
                    decoration: TextDecoration.underline,
                  ),
                ),
                child: const Text('Lupa password?'),
              ),
            ),
            const SizedBox(height: 11),
            SizedBox(
              height: 50,
              child: AttendayButton(
                key: const ValueKey('login-submit'),
                label: 'Login',
                onPressed: onSubmit,
                isLoading: loading,
                enabled: !loading,
                fullWidth: true,
                height: 50,
                borderRadius: AppRadius.xl,
                foregroundColor: AppColors.primary,
                backgroundColor: AppColors.background,
              ),
            ),
            if (onSignUp != null) ...[
              const SizedBox(height: 30),
              _OwnerSignUpCard(onPressed: loading ? null : onSignUp),
              const SizedBox(height: 32),
            ],
            const Center(
              child: _LoginLegalLinks(key: ValueKey('login-legal-links')),
            ),
          ],
        ),
      ),
    ),
  );
}

class _OwnerSignUpCard extends StatelessWidget {
  const _OwnerSignUpCard({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: Container(
      height: 146,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            AppColors.primary,
            AppColors.primaryContainer,
            AppColors.background,
          ],
          stops: [0, 0.48, 1],
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            height: 146,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Image.asset(
                'assets/images/owner_image.png',
                width: 84,
                height: 142,
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                semanticLabel: 'Pemilik usaha Attenday',
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 20,
                    child: Text(
                      'Baru bergabung?',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 20 / 16,
                        color: AppColors.black,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 40,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Buat akun untuk mulai mengelola bisnismu\n'
                        'serta undang stafmu untuk bergabung',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 20 / 12,
                          color: AppColors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const ValueKey('login-owner-signup'),
                    onPressed: onPressed,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.darkPrimary,
                      backgroundColor: Colors.transparent,
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      visualDensity: VisualDensity.compact,
                      textStyle: const TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 16 / 12,
                      ),
                      side: const BorderSide(color: AppColors.primary),
                      shape: const StadiumBorder(),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    iconAlignment: IconAlignment.end,
                    label: const Text('Daftar sebagai owner'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _LoginLegalLinks extends StatelessWidget {
  const _LoginLegalLinks({super.key});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontFamily: AppTypography.fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      height: 20 / 12,
      color: AppColors.background,
      decoration: TextDecoration.underline,
    );
    return RichText(
      text: const TextSpan(
        children: [
          TextSpan(text: 'Term of Service', style: style),
          TextSpan(text: ' · ', style: style),
          TextSpan(text: 'Privacy Policy', style: style),
        ],
      ),
    );
  }
}
