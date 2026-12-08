import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/extensions/responsive_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/simulated_banner.dart';
import '../../domain/usecases/login_user.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_error.dart';
import '../widgets/password_field.dart';

/// Email + password sign-in.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthProvider>();
    await auth.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;
    final status = auth.status;

    if (status == AuthStatus.authenticated) {
      context.go('/home');
    } else if (status == AuthStatus.otpRequired) {
      context.go('/verify-otp');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final submitting = auth.status == AuthStatus.loading;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SimulatedBanner(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      24.ht,
                      Icon(
                        Icons.account_balance_wallet_rounded,
                        size: 48.sp,
                        color: AppColors.primary,
                      ),
                      12.ht,
                      Text(
                        'Welcome back',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                      6.ht,
                      Text(
                        'Sign in to your wallet',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      28.ht,

                      if (auth.errorMessage != null) ...[
                        AuthError(message: auth.errorMessage!),
                        16.ht,
                      ],

                      AppTextField(
                        label: 'Email',
                        controller: _emailController,
                        hint: 'you@example.com',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        prefixIcon: Icons.mail_outline,
                        enabled: !submitting,
                        validator: (value) {
                          final email = value?.trim() ?? '';
                          if (email.isEmpty) return 'Enter your email';
                          if (!LoginUser.isEmail(email)) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      16.ht,
                      PasswordField(
                        label: 'Password',
                        controller: _passwordController,
                        obscure: _obscure,
                        onToggle: () => setState(() => _obscure = !_obscure),
                        enabled: !submitting,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        validator: (value) =>
                            (value == null || value.isEmpty)
                                ? 'Enter your password'
                                : null,
                      ),
                      8.ht,
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: submitting
                              ? null
                              : () => context.go('/forgot-password'),
                          child: const Text('Forgot password?'),
                        ),
                      ),
                      8.ht,
                      AppButton(
                        label: 'Sign in',
                        loading: submitting,
                        onPressed: submitting ? null : _submit,
                      ),
                      20.ht,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'New here?',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          4.wt,
                          TextButton(
                            onPressed:
                                submitting ? null : () => context.go('/register'),
                            child: const Text('Create an account'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
