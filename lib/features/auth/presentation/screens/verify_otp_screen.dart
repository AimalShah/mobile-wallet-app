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

/// Six-digit phone verification.
///
/// Success activates the wallet server-side, after which the user lands on the
/// dashboard (SRS `FR-AUTH-03`).
class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({super.key});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();

    await auth.confirmOtp(code: _codeController.text.trim());

    if (!mounted) return;
    if (auth.status == AuthStatus.authenticated) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final submitting = auth.status == AuthStatus.loading;
    final phone = auth.pendingPhone ?? auth.user?.phone ?? '';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SimulatedBanner(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: BackButton(onPressed: () => context.go('/login')),
                    ),
                    8.ht,
                    Icon(Icons.sms_outlined,
                        size: 44.sp, color: AppColors.primary),
                    12.ht,
                    Text('Verify your number',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall),
                    6.ht,
                    Text(
                      phone.isEmpty
                          ? 'Enter the 6-digit code we sent you.'
                          : 'Enter the 6-digit code sent to $phone.',
                      textAlign: TextAlign.center,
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
                      label: 'Verification code',
                      controller: _codeController,
                      hint: '123456',
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      prefixIcon: Icons.pin_outlined,
                      enabled: !submitting,
                      onSubmitted: (_) => _submit(),
                      validator: (v) {
                        final code = v?.trim() ?? '';
                        if (code.length != 6 || int.tryParse(code) == null) {
                          return 'Enter the 6-digit code';
                        }
                        return null;
                      },
                    ),
                    24.ht,
                    AppButton(
                      label: 'Verify and continue',
                      loading: submitting,
                      onPressed: submitting ? null : _submit,
                    ),
                    12.ht,
                    TextButton(
                      onPressed: submitting
                          ? null
                          : () => ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'A new code would be requested from the '
                                    'backend here.',
                                  ),
                                ),
                              ),
                      child: const Text('Resend code'),
                    ),
                    8.ht,
                    Text(
                      'Demo tip: the backend prints the OTP — no SMS is sent.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
