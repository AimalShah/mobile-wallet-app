import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/extensions/responsive_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/simulated_banner.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_error.dart';
import '../widgets/password_field.dart';

/// Account creation, followed by phone OTP verification.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _acceptedTerms = false;
  bool _showTermsError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formValid = _formKey.currentState?.validate() ?? false;
    if (!_acceptedTerms) {
      setState(() => _showTermsError = true);
    }
    if (!formValid || !_acceptedTerms) return;

    final auth = context.read<AuthProvider>();
    await auth.signUp(
      fullName: _nameController.text,
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;
    if (auth.status == AuthStatus.otpRequired) {
      context.go('/verify-otp');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final submitting = auth.isSubmitting;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SimulatedBanner(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: BackButton(
                          onPressed: () => context.go('/login'),
                        ),
                      ),
                      8.ht,
                      Text(
                        'Create your wallet',
                        style: theme.textTheme.headlineSmall,
                      ),
                      6.ht,
                      Text(
                        'One wallet per person. Your wallet activates after phone verification.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      24.ht,

                      if (auth.errorMessage != null) ...[
                        AuthError(message: auth.errorMessage!),
                        16.ht,
                      ],

                      AppTextField(
                        label: 'Full name',
                        controller: _nameController,
                        hint: 'Ali Khan',
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        prefixIcon: Icons.person_outline,
                        enabled: !submitting,
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? 'Enter your full name'
                            : null,
                      ),
                      16.ht,
                      AppTextField(
                        label: 'Email',
                        controller: _emailController,
                        hint: 'you@example.com',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        prefixIcon: Icons.mail_outline,
                        enabled: !submitting,
                        validator: (v) {
                          final email = v?.trim() ?? '';
                          if (email.isEmpty) return 'Enter your email';
                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(email)) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      16.ht,
                      AppTextField(
                        label: 'Mobile number',
                        controller: _phoneController,
                        hint: '0300 1234567',
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        prefixIcon: Icons.phone_outlined,
                        enabled: !submitting,
                        validator: (v) {
                          final phone =
                              v?.replaceAll(RegExp(r'[\s-]'), '') ?? '';
                          if (phone.isEmpty) return 'Enter your mobile number';
                          if (!RegExp(r'^(?:\+92|0)3\d{9}$').hasMatch(phone)) {
                            return 'Enter a valid number, e.g. 03001234567';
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
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Choose a password';
                          }
                          if (v.length < 8) return 'At least 8 characters';
                          return null;
                        },
                      ),
                      10.ht,
                      Text(
                        'Use at least 8 characters. This is a simulated wallet, but use a unique password.',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      14.ht,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 24.w,
                            height: 24.w,
                            child: Checkbox(
                              value: _acceptedTerms,
                              onChanged: submitting
                                  ? null
                                  : (value) => setState(() {
                                      _acceptedTerms = value ?? false;
                                      _showTermsError = false;
                                    }),
                            ),
                          ),
                          10.wt,
                          Expanded(
                            child: Text(
                              'I understand this is a simulated financial environment and no real money moves.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_showTermsError) ...[
                        6.ht,
                        Padding(
                          padding: EdgeInsets.only(left: 34.w),
                          child: Text(
                            'Please confirm before creating your account.',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.danger,
                            ),
                          ),
                        ),
                      ],
                      20.ht,
                      AppButton(
                        key: const Key('register_submit'),
                        label: 'Create account',
                        loading: submitting,
                        onPressed: submitting ? null : _submit,
                      ),
                      16.ht,
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Already have an account?',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          TextButton(
                            onPressed: submitting
                                ? null
                                : () => context.go('/login'),
                            child: const Text('Sign in'),
                          ),
                        ],
                      ),
                      8.ht,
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
