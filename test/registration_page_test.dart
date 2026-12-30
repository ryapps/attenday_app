import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/design_system/tokens/app_dimensions.dart';
import 'package:frontend/core/router/route_names.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/modules/auth/presentation/pages/registration_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('owner registration renders its shared fields and layout', (
    tester,
  ) async {
    _setViewport(tester);
    final router = _registrationRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byKey(const ValueKey('registration-header'))).height,
      240,
    );
    expect(find.text('Build your workspace.'), findsOneWidget);
    expect(find.text('Nama Lengkap'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Konfirmasi Password'), findsOneWidget);
    expect(
      tester.getSize(_fieldBox('registration-name-field')).height,
      AppDimensions.attendayTextFieldHeight,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('validates fields and terms before invoking submission', (
    tester,
  ) async {
    _setViewport(tester);
    final submissions = <(String, String, String)>[];
    final router = _registrationRouter(
      onSubmit: (name, email, password) =>
          submissions.add((name, email, password)),
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(_submitButton());
    await tester.tap(_submitButton());
    await tester.pumpAndSettle();
    expect(find.text('Nama wajib diisi.'), findsOneWidget);
    expect(find.text('Masukkan alamat email.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);
    expect(find.text('Masukkan kembali password.'), findsOneWidget);
    expect(find.text('Persetujuan wajib diberikan.'), findsOneWidget);
    expect(submissions, isEmpty);

    await _enterField(tester, 'registration-name-field', 'Owner Person');
    await _enterField(tester, 'registration-email-field', 'owner@example.com');
    await _enterField(tester, 'registration-password-field', 'pass1234');
    await _enterField(
      tester,
      'registration-confirm-password-field',
      'different',
    );
    await tester.ensureVisible(_submitButton());
    await tester.tap(_submitButton());
    await tester.pumpAndSettle();
    expect(find.text('Password belum sama.'), findsOneWidget);
    expect(submissions, isEmpty);

    await _enterField(
      tester,
      'registration-confirm-password-field',
      'pass1234',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('registration-terms')),
    );
    await tester.tap(find.byKey(const ValueKey('registration-terms')));
    await tester.pump();
    await tester.ensureVisible(_submitButton());
    await tester.tap(_submitButton());
    await tester.pumpAndSettle();

    expect(submissions, [('Owner Person', 'owner@example.com', 'pass1234')]);
    expect(find.text('registrasi sukses'), findsNothing);
  });

  testWidgets('password visibility is independent and links use callbacks', (
    tester,
  ) async {
    _setViewport(tester);
    var termsTapped = 0;
    var privacyTapped = 0;
    final router = _registrationRouter(
      onTermsOfServiceTap: () => termsTapped++,
      onPrivacyPolicyTap: () => privacyTapped++,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();

    final password = _textField('registration-password-field');
    final confirmation = _textField('registration-confirm-password-field');
    expect(tester.widget<TextField>(password).obscureText, isTrue);
    expect(tester.widget<TextField>(confirmation).obscureText, isTrue);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('registration-password-field')),
        matching: find.byTooltip('Tampilkan password'),
      ),
    );
    await tester.pump();
    expect(tester.widget<TextField>(password).obscureText, isFalse);
    expect(tester.widget<TextField>(confirmation).obscureText, isTrue);

    await tester.ensureVisible(find.text('Terms of Service'));
    await tester.tap(find.text('Terms of Service'));
    await tester.tap(find.text('Privacy Policy'));
    expect(termsTapped, 1);
    expect(privacyTapped, 1);
  });

  testWidgets('register login and back actions navigate existing routes', (
    tester,
  ) async {
    _setViewport(tester);
    final router = _registrationRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('registration-login')),
    );
    await tester.tap(find.byKey(const ValueKey('registration-login')));
    await tester.pumpAndSettle();
    expect(find.text('Login destination'), findsOneWidget);

    router.go(AppRoutes.ownerRegistration);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('registration-back')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome destination'), findsOneWidget);
  });

  testWidgets('registration scrolls on a compact viewport', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = _registrationRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(_submitButton());

    expect(tester.getRect(_submitButton()).bottom, lessThanOrEqualTo(640));
    expect(tester.takeException(), isNull);
  });

  testWidgets('registration footer remains above Android system insets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 917);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);

    for (final bottomInset in [24.0, 48.0]) {
      tester.view.viewPadding = FakeViewPadding(bottom: bottomInset);
      final router = _registrationRouter();
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      );
      await tester.pumpAndSettle();
      final loginLink = find.byKey(const ValueKey('registration-login'));
      await tester.ensureVisible(loginLink);

      expect(
        tester.getRect(loginLink).bottom,
        lessThanOrEqualTo(917 - bottomInset),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('registration controls remain reachable with the keyboard open', (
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
    final router = _registrationRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(_submitButton());

    expect(tester.getRect(_submitButton()).bottom, lessThanOrEqualTo(597));
    expect(tester.takeException(), isNull);
  });
}

GoRouter _registrationRouter({
  RegistrationSubmitCallback? onSubmit,
  VoidCallback? onTermsOfServiceTap,
  VoidCallback? onPrivacyPolicyTap,
}) => GoRouter(
  initialLocation: AppRoutes.ownerRegistration,
  routes: [
    GoRoute(
      path: AppRoutes.ownerRegistration,
      builder: (context, state) => RegistrationPage(
        onSubmit: onSubmit,
        onTermsOfServiceTap: onTermsOfServiceTap,
        onPrivacyPolicyTap: onPrivacyPolicyTap,
      ),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) =>
          const Scaffold(body: Text('Login destination')),
    ),
    GoRoute(
      path: AppRoutes.welcome,
      builder: (context, state) =>
          const Scaffold(body: Text('Welcome destination')),
    ),
  ],
);

Finder _fieldBox(String componentKey) => find.descendant(
  of: find.byKey(ValueKey(componentKey)),
  matching: find.byType(ClipRRect),
);

Finder _textField(String componentKey) => find.descendant(
  of: find.byKey(ValueKey(componentKey)),
  matching: find.byType(TextField),
);

Finder _submitButton() => find.byKey(const ValueKey('registration-submit'));

Future<void> _enterField(
  WidgetTester tester,
  String componentKey,
  String value,
) async {
  final field = _textField(componentKey);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
}

void _setViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(412, 917);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
