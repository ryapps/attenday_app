import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/router/route_names.dart';
import '../../bloc/auth_bloc.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(const SessionRestoreRequested());
  }

  void _continue(AuthState state) {
    if (state.status == AuthStatus.authenticated) {
      if (mounted) context.go(AppRoutes.home);
      return;
    }
    if (state.status != AuthStatus.unauthenticated) return;
    context.go(AppRoutes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      'assets/images/attenday_splash_logo.png',
      width: MediaQuery.sizeOf(context).width * 0.62,
      fit: BoxFit.contain,
      semanticLabel: 'Attenday',
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            (current.status == AuthStatus.authenticated ||
                current.status == AuthStatus.unauthenticated),
        listener: (context, state) => _continue(state),
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Center(
              child: BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  if (state.status == AuthStatus.failure) {
                    return Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          logo,
                          const SizedBox(height: 22),
                          Text(
                            state.message ??
                                'Tidak dapat memeriksa status sesi.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: () => context.read<AuthBloc>().add(
                              const SessionRestoreRequested(),
                            ),
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    );
                  }
                  return logo;
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
