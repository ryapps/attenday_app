import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:frontend/core/design_system/components/buttons/attenday_button.dart';
import 'package:frontend/core/design_system/tokens/app_colors.dart';
import 'package:frontend/core/design_system/tokens/app_radius.dart';
import 'package:frontend/core/design_system/tokens/app_typography.dart';
import 'package:frontend/core/router/route_names.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class GetStartedPage extends StatelessWidget {
  const GetStartedPage({super.key});

  static const _designWidth = 412.0;
  static const _designHeight = 917.0;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
    child: Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final scale = math.min(
            constraints.maxWidth / _designWidth,
            constraints.maxHeight / _designHeight,
          );
          return Center(
            child: SizedBox(
              width: _designWidth * scale,
              height: _designHeight * scale,
              child: FittedBox(
                fit: BoxFit.fill,
                child: SizedBox(
                  width: _designWidth,
                  height: _designHeight,
                  child: const _GetStartedCanvas(),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _GetStartedCanvas extends StatelessWidget {
  const _GetStartedCanvas();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      SizedBox(
        width: double.infinity,
        height: 493,
        child: ClipPath(
          key: const ValueKey('get-started-hero'),
          clipper: const _GetStartedHeroClipper(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF00A6F5),
                      Color(0xFF006BFA),
                      Color(0xFF002572),
                    ],
                    stops: [0, 0.5, 1],
                  ),
                ),
              ),
              Positioned(
                top: 142,
                left: (412 - 160) / 2,
                width: 160,
                height: 350,
                child: Image.asset(
                  key: const ValueKey('get-started-employee-image'),
                  'assets/images/get_started_employee.png',
                  fit: BoxFit.cover,
                  alignment: const Alignment(-0.4, 0),
                  filterQuality: FilterQuality.high,
                  semanticLabel: 'Anggota tim Attenday',
                ),
              ),
              Positioned(
                top: 50,
                left: (412 - 190) / 2,
                width: 190,
                height: 39,
                child: Image.asset(
                  key: const ValueKey('get-started-logo-image'),
                  'assets/images/attenday_logo_white_cropped.png',
                  fit: BoxFit.fill,
                  semanticLabel: 'Attenday',
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 44),
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 200,
            height: 56,
            child: const Text(
              'Manage your team, simplify your work.',
              key: ValueKey('get-started-heading'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                height: 28 / 20,
                color: AppColors.black,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: 284,
            height: 40,
            child: const Text(
              'Kelola jadwal, tugas, dan aktivitas staf dalam satu tempat.',
              key: ValueKey('get-started-description'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w400,
                height: 20 / 14,
                color: AppColors.black,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 51),
      SizedBox(
        width: 372,
        height: 50,
        child: SizedBox.expand(
          key: const ValueKey('get-started-sign-up'),
          child: AttendayButton(
            label: 'Ayo Mulai!',
            onPressed: () => context.push(AppRoutes.ownerRegistration),
            fullWidth: true,
            height: 50,
            borderRadius: AppRadius.xl,
          ),
        ),
      ),
      const SizedBox(height: 15),
      SizedBox(
        width: 372,
        height: 52,
        child: SizedBox.expand(
          key: const ValueKey('get-started-login'),
          child: AttendayButton(
            label: 'Login',
            variant: AttendayButtonVariant.outlined,
            onPressed: () => context.push(AppRoutes.login),
            fullWidth: true,
            height: 52,
            borderRadius: AppRadius.xl,
            foregroundColor: AppColors.black,
            borderColor: AppColors.primary,
          ),
        ),
      ),
    ],
  );
}

class _GetStartedHeroClipper extends CustomClipper<Path> {
  const _GetStartedHeroClipper();

  @override
  Path getClip(Size size) {
    final scaleX = size.width / 412;
    final scaleY = size.height / 493;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, 287 * scaleY)
      ..cubicTo(
        size.width,
        400.771 * scaleY,
        319.771 * scaleX,
        size.height,
        206 * scaleX,
        size.height,
      )
      ..cubicTo(
        92.2293 * scaleX,
        size.height,
        0,
        400.771 * scaleY,
        0,
        287 * scaleY,
      )
      ..close();
  }

  @override
  bool shouldReclip(covariant _GetStartedHeroClipper oldClipper) => false;
}
