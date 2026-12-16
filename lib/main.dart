import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/navigation/main_shell_page.dart';
import 'package:privagate_mobile/core/security/screen_protection_service.dart';
import 'package:privagate_mobile/core/security/zero_pii_observer.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:privagate_mobile/features/auth/presentation/bloc/auth_event.dart';
import 'package:privagate_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:privagate_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:privagate_mobile/features/auth/presentation/pages/splash_page.dart';
import 'package:privagate_mobile/features/evaluation/presentation/bloc/evaluation_bloc.dart';
import 'package:privagate_mobile/features/governance/presentation/bloc/governance_bloc.dart';
import 'package:privagate_mobile/features/protection/data/datasources/protection_local_engine_datasource.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_bloc.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/shield_flow_bloc.dart';
import 'package:privagate_mobile/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installZeroPiiErrorHandlers();
  Bloc.observer = const ZeroPiiBlocObserver();
  await initDependencies();
  runApp(const PrivaGateApp());
}

class PrivaGateApp extends StatefulWidget {
  final bool skipSplash;

  const PrivaGateApp({super.key, this.skipSplash = false});

  @override
  State<PrivaGateApp> createState() => _PrivaGateAppState();
}

class _PrivaGateAppState extends State<PrivaGateApp> {
  late bool _splashDone;

  @override
  void initState() {
    super.initState();
    _splashDone = widget.skipSplash;
  }

  @override
  Widget build(BuildContext context) {
    final localeController = sl<LocaleController>();
    final runtimeConfig =
        sl.isRegistered<RuntimeConfig>() ? sl<RuntimeConfig>() : null;

    return LocaleScope(
      controller: localeController,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (_) => sl<AuthBloc>()..add(const AuthCheckRequested()),
          ),
          BlocProvider<ProtectionBloc>(
            create: (_) => sl<ProtectionBloc>(),
          ),
          BlocProvider<ShieldFlowBloc>(
            create: (_) => sl<ShieldFlowBloc>(),
          ),
          BlocProvider<EvaluationBloc>(
            create: (_) => sl<EvaluationBloc>(),
          ),
          BlocProvider<GovernanceBloc>(
            create: (_) => sl<GovernanceBloc>(),
          ),
        ],
        child: ListenableBuilder(
          listenable: runtimeConfig != null
              ? Listenable.merge([localeController, runtimeConfig])
              : localeController,
          builder: (context, _) {
            return MaterialApp(
              title: 'PRIVAGATE',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: runtimeConfig?.themeMode ?? ThemeMode.light,
              builder: (context, child) {
                return PrivacyAppSwitcherGuard(
                  onAppDetached: () {
                    if (sl.isRegistered<ProtectionLocalEngineDataSource>()) {
                      sl<ProtectionLocalEngineDataSource>().purgeAll();
                    }
                  },
                  child: Directionality(
                    textDirection: localeController.isRtl
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    child: child ?? const SizedBox.shrink(),
                  ),
                );
              },
              home: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: !_splashDone
                    ? SplashPage(
                        key: const ValueKey('splash'),
                        onFinished: () {
                          if (mounted) setState(() => _splashDone = true);
                        },
                      )
                    : KeyedSubtree(
                        key: const ValueKey('app_root'),
                        child: BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) {
                            if (state is AuthInitial) {
                              return const Scaffold(
                                backgroundColor: AppColors.sovereignNavy,
                                body: Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                                ),
                              );
                            }
                            if (state is AuthAuthenticated) {
                              return MainShellPage(user: state.user);
                            }
                            return const LoginPage();
                          },
                        ),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}
