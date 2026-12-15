import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/security/screen_protection_service.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/core/widgets/privagate_body_kit.dart';
import 'package:privagate_mobile/core/widgets/privagate_logo_badge.dart';
import 'package:privagate_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:privagate_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:privagate_mobile/features/auth/presentation/bloc/auth_event.dart';
import 'package:privagate_mobile/features/auth/presentation/bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SensitiveScreenMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'analyst@bna-demo.dz');
  final _passwordController = TextEditingController(text: 'himaya2026');
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
          AuthLoginRequested(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    const demoAccounts = AuthMockDataSource.demoAccounts;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.slateSurface,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.slateSurface,
        body: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.riskCrimson,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;

            return SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Crisp high-contrast dark emblem on Cool Pearl canvas
                        Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(76 * 0.26),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.sovereignNavy
                                      .withValues(alpha: 0.14),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const PrivagateLogoBadge(size: 76),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'PRIVAGATE',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.sovereignNavy,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.0,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.tr('app.tagline'),
                          textAlign: TextAlign.center,
                          style: AppTypography.caption,
                        ),
                        const SizedBox(height: 28),

                        // Minimal White Login Card
                        PrivagateSurfaceCard(
                          padding: const EdgeInsets.all(20),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  context.tr('auth.signInTitle'),
                                  style: AppTypography.screenTitle.copyWith(
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  style: AppTypography.bodyDocument,
                                  decoration: InputDecoration(
                                    labelText: context.tr('auth.emailLabel'),
                                    prefixIcon: const Icon(
                                      Icons.alternate_email_rounded,
                                      size: 20,
                                      color: AppColors.slateMuted,
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return context.tr('auth.emailLabel');
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  style: AppTypography.bodyDocument,
                                  decoration: InputDecoration(
                                    labelText: context.tr('auth.passwordLabel'),
                                    prefixIcon: const Icon(
                                      Icons.lock_outline_rounded,
                                      size: 20,
                                      color: AppColors.slateMuted,
                                    ),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 20,
                                        color: AppColors.slateMuted,
                                      ),
                                      onPressed: () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      ),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return context.tr('auth.passwordLabel');
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),
                                PrivagatePrimaryCta(
                                  label: isLoading
                                      ? context.tr('auth.authenticating')
                                      : context.tr('auth.signInCta'),
                                  icon: Icons.shield_outlined,
                                  isLoading: isLoading,
                                  onPressed: _submitLogin,
                                ),
                                const SizedBox(height: 20),

                                // Compact Divider + Single-Row Horizontal Sandbox Demo Buttons
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Divider(
                                        color: AppColors.slateBorder,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Text(
                                        context
                                            .tr('auth.quickDemoDivider')
                                            .toUpperCase(),
                                        style: AppTypography.sectionOverline
                                            .copyWith(fontSize: 10.5),
                                      ),
                                    ),
                                    const Expanded(
                                      child: Divider(
                                        color: AppColors.slateBorder,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    for (var i = 0;
                                        i < demoAccounts.length;
                                        i++) ...[
                                      if (i > 0) const SizedBox(width: 8),
                                      Expanded(
                                        child: _SandboxBankButton(
                                          code: demoAccounts[i].institutionCode,
                                          disabled: isLoading,
                                          onTap: () {
                                            HapticFeedback.selectionClick();
                                            context.read<AuthBloc>().add(
                                                  AuthDemoLoginRequested(
                                                    institutionCode:
                                                        demoAccounts[i]
                                                            .institutionCode,
                                                  ),
                                                );
                                          },
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _SandboxBankButton extends StatelessWidget {
  final String code;
  final bool disabled;
  final VoidCallback onTap;

  const _SandboxBankButton({
    required this.code,
    required this.disabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.slateSurface,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: AppColors.slateBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.account_balance_rounded,
                size: 14,
                color: AppColors.protectionCobalt,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    code,
                    maxLines: 1,
                    style: const TextStyle(
                      color: AppColors.sovereignNavy,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
