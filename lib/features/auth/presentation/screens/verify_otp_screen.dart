import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/extensions/responsive_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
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
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  String? _localError;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _focusNodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _code => _controllers.map((c) => c.text).join();

  void _onChanged(int index, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 1) {
      // Handle paste/autofill of the full code.
      for (var i = 0; i < 6; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final nextIndex = digits.length.clamp(0, 5);
      _focusNodes[nextIndex].requestFocus();
      setState(() => _localError = null);
      return;
    }

    _controllers[index].text = digits;
    _controllers[index].selection = TextSelection.collapsed(
      offset: _controllers[index].text.length,
    );
    if (digits.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (digits.isEmpty && index > 0) {
      // Clearing a cell (e.g. with backspace) moves focus back so the user
      // can correct an earlier digit without tapping it.
      _focusNodes[index - 1].requestFocus();
    }
    if (_localError != null) {
      setState(() => _localError = null);
    } else {
      setState(() {});
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final code = _code;
    if (code.length != 6 || int.tryParse(code) == null) {
      setState(() => _localError = 'Enter the 6-digit code we sent you.');
      return;
    }

    final auth = context.read<AuthProvider>();
    await auth.confirmOtp(code: code);

    if (!mounted) return;
    if (auth.status == AuthStatus.authenticated) {
      context.go('/home');
    }
  }

  String _formatSeconds(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final submitting = auth.isSubmitting;
    final resending = auth.isResendingOtp;
    final phone = auth.pendingOtpPhone ?? '';
    final canSubmit = _code.length == 6 && !submitting && !resending;
    final seconds = auth.otpSecondsRemaining;
    final cooldown = auth.otpResendCooldownRemaining;

    final expiryLabel = seconds > 0
        ? 'Code expires in ${_formatSeconds(seconds)}'
        : 'Code may have expired. Request a new one.';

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
                    Center(
                      child: Container(
                        width: 64.w,
                        height: 64.w,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.sms_outlined,
                          size: 30.sp,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    16.ht,
                    Text(
                      'Verify your number',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    8.ht,
                    Text(
                      phone.isEmpty
                          ? 'Enter the 6-digit code we sent to your phone.'
                          : 'Enter the 6-digit code sent to $phone.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    24.ht,
                    if (auth.errorMessage != null) ...[
                      AuthError(
                        message: auth.errorMessage!,
                        onDismiss: () =>
                            context.read<AuthProvider>().clearError(),
                      ),
                      12.ht,
                    ],
                    if (_localError != null) ...[
                      AuthError(
                        message: _localError!,
                        onDismiss: () => setState(() => _localError = null),
                      ),
                      12.ht,
                    ],
                    if (auth.otpNotice != null) ...[
                      _Notice(message: auth.otpNotice!),
                      12.ht,
                    ],
                    _OtpCells(
                      controllers: _controllers,
                      focusNodes: _focusNodes,
                      enabled: !submitting && !resending,
                      onChanged: _onChanged,
                      onSubmitted: _submit,
                    ),
                    14.ht,
                    Text(
                      expiryLabel,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: seconds == 0
                            ? AppColors.warning
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    6.ht,
                    Text(
                      'For security, codes expire in 5 minutes and have limited attempts.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    24.ht,
                    AppButton(
                      label: 'Verify and continue',
                      loading: submitting,
                      onPressed: canSubmit ? _submit : null,
                    ),
                    12.ht,
                    TextButton(
                      onPressed: auth.canResendOtp
                          ? () =>
                                context.read<AuthProvider>().requestOtpResend()
                          : null,
                      child: Text(
                        resending
                            ? 'Sending code...'
                            : cooldown > 0
                            ? 'Resend code in ${cooldown}s'
                            : 'Resend code',
                      ),
                    ),
                    8.ht,
                    Text(
                      'This is a simulated environment. No real SMS is sent; the backend provides the OTP for demo/testing.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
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

class _OtpCells extends StatelessWidget {
  const _OtpCells({
    required this.controllers,
    required this.focusNodes,
    required this.enabled,
    required this.onChanged,
    required this.onSubmitted,
  });

  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final bool enabled;
  final void Function(int index, String value) onChanged;
  final Future<void> Function() onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(6, (index) {
        return SizedBox(
          width: 46.w,
          child: TextField(
            controller: controllers[index],
            focusNode: focusNodes[index],
            enabled: enabled,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 1,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              counterText: '',
              contentPadding: EdgeInsets.symmetric(vertical: 12.h),
              filled: true,
              fillColor: AppColors.surfaceInput,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(1),
            ],
            onChanged: (value) => onChanged(index, value),
            onSubmitted: (_) {
              if (index == 5) onSubmitted();
            },
          ),
        );
      }),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.successContainer,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 18.sp,
            color: AppColors.success,
          ),
          8.wt,
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
