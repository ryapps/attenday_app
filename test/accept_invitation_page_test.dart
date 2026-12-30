import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/modules/auth/data/auth_repository.dart';
import 'package:frontend/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/modules/invitation/data/invitation_repository.dart';
import 'package:frontend/modules/invitation/presentation/bloc/invitation_bloc.dart';
import 'package:frontend/modules/invitation/presentation/pages/accept_invitation_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('invitation entry does not offer employee account registration', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthBloc(AuthRepository(client: Dio()))),
          BlocProvider(
            create: (_) => InvitationBloc(InvitationRepository(client: Dio())),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const AcceptInvitationPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Buat akun karyawan'), findsNothing);
    expect(find.text('Masuk ke akun'), findsOneWidget);
  });
}
