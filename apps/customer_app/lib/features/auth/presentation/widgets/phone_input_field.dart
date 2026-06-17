// feature: auth | layer: presentation

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/phone_validator.dart';

/// Indian +91 phone input with 10-digit validation.
class PhoneInputField extends StatelessWidget {
  const PhoneInputField({
    required this.name,
    super.key,
  });

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return FormBuilderTextField(
      name: name,
      keyboardType: TextInputType.number,
      maxLength: 10,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
      ],
      validator: FormBuilderValidators.compose([
        FormBuilderValidators.required(
          errorText: l10n.phoneRequired,
        ),
        (value) {
          if (value == null || !PhoneValidator.isValidIndianMobile(value)) {
            return l10n.phoneInvalid;
          }
          return null;
        },
      ]),
      style: AppTextStyles.bodyLarge,
      decoration: InputDecoration(
        labelText: l10n.phoneLabel,
        hintText: l10n.phoneHint,
        counterText: '',
        prefixIcon: const _CountryCodePrefix(),
      ),
    );
  }
}

class _CountryCodePrefix extends StatelessWidget {
  const _CountryCodePrefix();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.xs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.countryCode,
            style: AppTextStyles.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(width: AppSpacing.xs),
          const SizedBox(
            height: AppSpacing.lg,
            child: VerticalDivider(
              width: 1,
              color: AppColors.border,
            ),
          ),
        ],
      ),
    );
  }
}
