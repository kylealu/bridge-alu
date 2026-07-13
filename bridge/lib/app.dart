import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme.dart';
import 'features/auth/auth_cubit.dart';
import 'features/auth/onboarding_screen.dart';
import 'features/home/home_shell.dart';
import 'repositories/application_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/opportunity_repository.dart';
import 'repositories/startup_repository.dart';

class BridgeApp extends StatelessWidget {
  const BridgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Repositories are provided once at the top. Every screen reads the
    // interface type via context.read<...Repository>(), never the Firebase impl.
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => FirebaseAuthRepository()),
        RepositoryProvider<StartupRepository>(create: (_) => FirebaseStartupRepository()),
        RepositoryProvider<OpportunityRepository>(create: (_) => FirebaseOpportunityRepository()),
        RepositoryProvider<ApplicationRepository>(create: (_) => FirebaseApplicationRepository()),
      ],
      child: BlocProvider(
        create: (ctx) => AuthCubit(ctx.read<AuthRepository>()),
        child: MaterialApp(
          title: 'Bridge',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          home: const _Root(),
        ),
      ),
    );
  }
}

// Routes on auth state: loading -> onboarding/login -> role-aware home.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    // BlocConsumer: the builder swaps the root screen on auth state, and the
    // listener clears any auth screens (login/signup) pushed on top the moment
    // sign-in succeeds, so a new account lands straight on the home screen.
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.unknown:
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          case AuthStatus.authenticated:
            return HomeShell(user: state.user!);
          case AuthStatus.unauthenticated:
            return const OnboardingScreen();
        }
      },
    );
  }
}
