import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/auth/data/auth_repository.dart';
import 'package:frontend/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/modules/auth/presentation/pages/onboarding/splash_page.dart';
import 'package:material_ui/material_ui.dart';

class _IdleAuthBloc extends AuthBloc {
  _IdleAuthBloc() : super(AuthRepository(client: Dio()));

  @override
  void add(AuthEvent event) {}
}

void main() {
  testWidgets('splash shows only the centered Attenday logo while restoring', (
    tester,
  ) async {
    final authBloc = _IdleAuthBloc();

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: const SplashPage(),
        ),
      ),
    );
    await tester.pump();

    final logoFinder = find.byType(Image);
    expect(logoFinder, findsOneWidget);
    expect(tester.widget<Image>(logoFinder).semanticLabel, 'Attenday');
    expect(find.text('Kelola tim kerja lebih mudah.'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    final logoRect = tester.getRect(logoFinder);
    final viewportSize = tester.getSize(find.byType(Scaffold));
    expect(logoRect.center.dx, closeTo(viewportSize.width / 2, 0.1));
    expect(logoRect.center.dy, closeTo(viewportSize.height / 2, 0.1));
  });
}
