import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/design_system/tokens/app_colors.dart';
import 'package:frontend/core/router/route_names.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/modules/auth/data/auth_repository.dart';
import 'package:frontend/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/modules/auth/presentation/pages/get_started_page.dart';
import 'package:frontend/modules/auth/presentation/pages/onboarding/splash_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Figma logo, employee photo, and original mask are bundled', () async {
    final logo = await rootBundle.load('assets/images/attenday_logo_white.png');
    final croppedLogo = await rootBundle.load(
      'assets/images/attenday_logo_white_cropped.png',
    );
    final employee = await rootBundle.load(
      'assets/images/get_started_employee.png',
    );
    final mask = await rootBundle.loadString(
      'assets/images/get_started_mask.svg',
    );

    expect(logo.lengthInBytes, greaterThan(0));
    expect(croppedLogo.lengthInBytes, greaterThan(0));
    expect(employee.lengthInBytes, greaterThan(0));
    expect(mask, contains('M0 0L412 0V287'));
  });

  testWidgets('Get Started matches the 412 by 917 Figma layout', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 917);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const GetStartedPage()),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byKey(const ValueKey('get-started-hero'))),
      const Size(412, 493),
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('get-started-logo-image'))),
      const Rect.fromLTWH(122.5, 50, 167, 39),
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('get-started-employee-image'))),
      const Rect.fromLTWH(110.5, 110, 191, 383),
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('get-started-heading'))),
      const Rect.fromLTWH(113, 537, 186, 56),
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('get-started-description'))),
      const Rect.fromLTWH(64, 603, 284, 40),
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('get-started-sign-up'))),
      const Rect.fromLTWH(20, 694, 372, 50),
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('get-started-login'))),
      const Rect.fromLTWH(20, 759, 372, 52),
    );
    expect(find.text('Manage your team,\nsimplify your work.'), findsOneWidget);
    expect(
      find.text('Kelola jadwal, tugas, dan aktivitas staf dalam satu tempat.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Get Started scales down for a smaller device', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const GetStartedPage()),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getRect(find.byKey(const ValueKey('get-started-hero'))).width,
      lessThanOrEqualTo(360),
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('get-started-sign-up'))).width,
      lessThanOrEqualTo(360),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Get Started actions remain above Android system insets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 917);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);

    for (final bottomInset in [24.0, 48.0]) {
      tester.view.viewPadding = FakeViewPadding(bottom: bottomInset);
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const GetStartedPage()),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.byKey(const ValueKey('get-started-login'))).bottom,
        lessThanOrEqualTo(917 - bottomInset),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Get Started buttons open existing routes', (tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.welcome,
      routes: [
        GoRoute(
          path: AppRoutes.welcome,
          builder: (context, state) => const GetStartedPage(),
        ),
        GoRoute(
          path: AppRoutes.ownerRegistration,
          builder: (context, state) =>
              const Scaffold(body: Text('Existing sign-up destination')),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) =>
              const Scaffold(body: Text('Existing login destination')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );

    await tester.tap(find.text('Ayo Mulai!'));
    await tester.pumpAndSettle();
    expect(find.text('Existing sign-up destination'), findsOneWidget);

    router.go(AppRoutes.welcome);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Existing login destination'), findsOneWidget);
  });

  testWidgets('Splash continues to Get Started after session restore', (
    tester,
  ) async {
    final authBloc = _IdleAuthBloc();
    addTearDown(authBloc.close);
    final router = GoRouter(
      initialLocation: AppRoutes.splash,
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => const SplashPage(),
        ),
        GoRoute(
          path: AppRoutes.welcome,
          builder: (context, state) => const GetStartedPage(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pump();

    authBloc.completeSessionRestore();
    await tester.pumpAndSettle();

    expect(find.text('Ayo Mulai!'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Splash content respects Android system insets', (tester) async {
    tester.view.physicalSize = const Size(412, 917);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);

    final authBloc = _IdleAuthBloc();
    addTearDown(authBloc.close);
    for (final bottomInset in [24.0, 48.0]) {
      tester.view.viewPadding = FakeViewPadding(bottom: bottomInset);
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: const MaterialApp(home: SplashPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.byType(Image).first).bottom,
        lessThanOrEqualTo(917 - bottomInset),
      );
      expect(tester.takeException(), isNull);
    }
  });

  test(
    'navigation targets reuse the existing login and owner registration routes',
    () {
      expect(AppRoutes.login, '/login');
      expect(AppRoutes.ownerRegistration, '/register/owner');
      expect(AppColors.primary, const Color(0xFF006BFA));
    },
  );
}

class _IdleAuthBloc extends AuthBloc {
  _IdleAuthBloc() : super(AuthRepository(client: Dio()));

  @override
  void add(AuthEvent event) {}

  void completeSessionRestore() {
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
