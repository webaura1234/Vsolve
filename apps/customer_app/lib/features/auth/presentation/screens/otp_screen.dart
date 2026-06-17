// feature: auth | layer: presentation

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/skeleton_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/phone_validator.dart';
import '../providers/auth_provider.dart';
import '../widgets/otp_input_field.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, this.phone});

  final String? phone;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpKey = GlobalKey<OtpInputFieldState>();
  bool _isVerifying = false;
  bool _isResending = false;
  String? _errorMessage;
  String _currentOtp = '';
  int _resendSeconds = 30;
  Timer? _resendTimer;

  String? get _phone => widget.phone;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) => _validatePhone());
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  void _validatePhone() {
    final phone = _phone;
    if (phone == null || !PhoneValidator.isValidE164(phone)) {
      context.go(AppRoutes.login);
    }
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 30);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  Future<void> _verifyOtp(String otp) async {
    final phone = _phone;
    if (phone == null || _isVerifying || otp.length != OtpInputField.length) {
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    final result = await ref.read(authProvider.notifier).verifyOtp(
          phone: phone,
          otp: otp,
        );

    if (!mounted) return;

    setState(() => _isVerifying = false);

    switch (result) {
      case Success():
        // GoRouter redirect sends authenticated users to home.
        break;
      case Failure(:final message):
        setState(() => _errorMessage = message);
        _otpKey.currentState?.clear();
    }
  }

  Future<void> _resendOtp() async {
    final phone = _phone;
    if (phone == null || _isResending || _resendSeconds > 0) return;

    setState(() {
      _isResending = true;
      _errorMessage = null;
    });

    final result = await ref.read(authProvider.notifier).sendOtp(phone);

    if (!mounted) return;

    setState(() => _isResending = false);

    switch (result) {
      case Success():
        _otpKey.currentState?.clear();
        _startResendTimer();
      case Failure(:final message):
        setState(() => _errorMessage = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = _phone;

    if (phone == null || !PhoneValidator.isValidE164(phone)) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: SkeletonCard(height: AppSpacing.buttonHeight)),
      );
    }

    final formattedPhone = PhoneValidator.formatDisplay(phone);
    final canResend = _resendSeconds == 0 && !_isResending;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.login),
        ),
        title: Text(
          l10n.otpTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPaddingH,
          ),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Text(
                l10n.otpSubtitle,
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                formattedPhone,
                style: AppTextStyles.titleMedium,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xl),
              if (_isVerifying)
                const SkeletonCard(height: AppSpacing.inputHeight)
              else
                OtpInputField(
                  key: _otpKey,
                  enabled: !_isVerifying,
                  hasError: _errorMessage != null,
                  onCompleted: _verifyOtp,
                  onChanged: (value) {
                    setState(() {
                      _currentOtp = value;
                      if (_errorMessage != null) {
                        _errorMessage = null;
                      }
                    });
                  },
                ),
              if (_errorMessage != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _errorMessage!,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.error,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              if (_isResending)
                const SkeletonCard(
                  height: AppSpacing.md,
                  width: 120,
                )
              else if (_resendSeconds > 0)
                Text(
                  l10n.otpResendTimer(_resendSeconds),
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                )
              else
                TextButton(
                  onPressed: canResend ? _resendOtp : null,
                  child: Text(
                    l10n.otpResend,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: canResend
                          ? AppColors.primary
                          : AppColors.disabled,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              const Spacer(flex: 5),
              AppButton(
                label: l10n.verifyOtpButton,
                isLoading: _isVerifying,
                isEnabled: _currentOtp.length == OtpInputField.length,
                onPressed: () => _verifyOtp(_currentOtp),
              ),
              const SizedBox(height: AppSpacing.xxxl),
            ],
          ),
        ),
      ),
    );
  }
}
