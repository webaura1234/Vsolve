// feature: auth | layer: presentation

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/phone_validator.dart';
import '../../data/mock_auth.dart';
import '../providers/auth_provider.dart';
import '../widgets/phone_input_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _isSending = false;
  String? _errorMessage;

  Future<void> _sendOtp() async {
    if (_isSending) return;

    final formState = _formKey.currentState;
    if (formState == null) return;

    if (!formState.saveAndValidate()) return;

    final digits = PhoneValidator.normalizeDigits(
      formState.value['phone'] as String,
    );
    final phone = PhoneValidator.toE164(digits);

    setState(() {
      _isSending = true;
      _errorMessage = null;
    });

    final result = await ref.read(authProvider.notifier).sendOtp(phone);

    if (!mounted) return;

    setState(() => _isSending = false);

    switch (result) {
      case Success():
        context.push('${AppRoutes.otp}?phone=${Uri.encodeComponent(phone)}');
      case Failure(:final message):
        setState(() => _errorMessage = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPaddingH,
          ),
          child: FormBuilder(
            key: _formKey,
            child: Column(
              children: [
                const Spacer(flex: 2),
                Text(
                  l10n.loginTitle,
                  style: AppTextStyles.headlineMedium,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.loginSubtitle,
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xl),
                const PhoneInputField(name: 'phone'),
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
                if (MockAuth.enabled) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.mockAuthHint,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.primary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const Spacer(flex: 5),
                AppButton(
                  label: l10n.sendOtpButton,
                  isLoading: _isSending,
                  onPressed: _sendOtp,
                ),
                const SizedBox(height: AppSpacing.xxxl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
