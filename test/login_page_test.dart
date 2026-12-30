import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/design_system/tokens/app_colors.dart';
import 'package:frontend/core/router/route_names.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/modules/auth/data/auth_repository.dart';
import 'package:frontend/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/modules/auth/presentation/pages/login_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('login fields accept input and toggle password visibility', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AuthBloc(AuthRepository(client: Dio())),
        child: MaterialApp(theme: AppTheme.light, home: const LoginPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(_fieldBox('login-email-field')).height, 52);
    expect(tester.getSize(_fieldBox('login-password-field')).height, 52);
    expect(
      tester.widget<Text>(find.text('Contoh: nama@gmail.com')).style?.color,
      AppColors.background,
    );
    await tester.enterText(
      _textField('login-email-field'),
      'owner@example.com',
    );
    expect(find.text('owner@example.com'), findsOneWidget);

    final passwordField = tester.widget<TextField>(
      _textField('login-password-field'),
    );
    expect(passwordField.obscureText, isTrue);

    await tester.tap(_passwordVisibilityButton());
    await tester.pump();
    expect(
      tester.widget<TextField>(_textField('login-password-field')).obscureText,
      isFalse,
    );

    await tester.tap(find.byKey(const ValueKey('login-forgot-password')));
    await tester.pump();
    expect(find.text('Fitur lupa password belum tersedia.'), findsOneWidget);
    expect(find.text('Good to see you again.'), findsOneWidget);
  });

  testWidgets('login validates email without submitting invalid credentials', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AuthBloc(AuthRepository(client: Dio())),
        child: MaterialApp(theme: AppTheme.light, home: const LoginPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pump();

    expect(find.text('Masukkan alamat email.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
  });

  testWidgets('owner sign-up card uses the existing owner registration route', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: AppRoutes.login,
      routes: [
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: AppRoutes.ownerRegistration,
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Owner registration route')),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AuthBloc(AuthRepository(client: Dio())),
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('login-owner-signup')),
    );
    await tester.tap(find.byKey(const ValueKey('login-owner-signup')));
    await tester.pumpAndSettle();

    expect(find.text('Owner registration route'), findsOneWidget);
  });

  testWidgets('invitation login does not expose a public registration action', (
    tester,
  ) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AuthBloc(AuthRepository(client: Dio())),
        child: MaterialApp(
          theme: AppTheme.light,
          home: const LoginPage(invitationToken: 'invitation-token'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('login-owner-signup')), findsNothing);
  });

  testWidgets('login legal links remain above Android system insets', (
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
        BlocProvider(
          create: (_) => AuthBloc(AuthRepository(client: Dio())),
          child: MaterialApp(theme: AppTheme.light, home: const LoginPage()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('login-legal-links')),
      );

      expect(
        tester.getRect(find.byKey(const ValueKey('login-legal-links'))).bottom,
        lessThanOrEqualTo(917 - bottomInset),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('login controls remain reachable with the keyboard open', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 917);
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(bottom: 24);
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);
    addTearDown(tester.view.resetViewInsets);

    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AuthBloc(AuthRepository(client: Dio())),
        child: MaterialApp(theme: AppTheme.light, home: const LoginPage()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('login-submit')));

    expect(
      tester.getRect(find.byKey(const ValueKey('login-submit'))).bottom,
      lessThanOrEqualTo(917 - 320),
    );
    expect(tester.takeException(), isNull);
  });
}

Finder _textField(String componentKey) => find.descendant(
  of: find.byKey(ValueKey(componentKey)),
  matching: find.byType(TextField),
);

Finder _fieldBox(String componentKey) => find.descendant(
  of: find.byKey(ValueKey(componentKey)),
  matching: find.byType(ClipRRect),
);

Finder _passwordVisibilityButton() => find.descendant(
  of: find.byKey(const ValueKey('login-password-field')),
  matching: find.byType(IconButton),
);
