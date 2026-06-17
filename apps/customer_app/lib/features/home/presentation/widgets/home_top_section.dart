// feature: home | layer: presentation

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import 'home_search_bar.dart';
import 'vsolve_logo.dart';

/// Unified purple top block: header, location, and search — matches Stitch mockup.
class HomeTopSection extends StatelessWidget {
  const HomeTopSection({
    required this.walletBalance,
    required this.location,
    super.key,
  });

  final String walletBalance;
  final String location;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primaryDark, AppColors.headerPurple],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppSpacing.radiusLg),
          bottomRight: Radius.circular(AppSpacing.radiusLg),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
            AppSpacing.md,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.menu, color: AppColors.textOnPrimary),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const VSolveLogo(size: 26),
                        const SizedBox(width: AppSpacing.xxs),
                        Flexible(
                          child: Column(
                            children: [
                              RichText(
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'V ',
                                      style: AppTextStyles.titleLarge.copyWith(
                                        color: AppColors.accent,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 20,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'SOLVE HUB',
                                      style: AppTextStyles.titleLarge.copyWith(
                                        color: AppColors.textOnPrimary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 18,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                l10n.brandTagline,
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: AppColors.accent,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.6,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.notifications_none,
                          color: AppColors.textOnPrimary,
                        ),
                      ),
                      const Positioned(
                        right: 14,
                        top: 14,
                        child: CircleAvatar(
                          radius: 4,
                          backgroundColor: AppColors.notificationBadge,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.walletBackground,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 14,
                          color: AppColors.walletText,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Text(
                          walletBalance,
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.walletText,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(
                    Icons.location_on,
                    color: AppColors.accent,
                    size: 16,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Expanded(
                    child: Text(
                      location,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textOnPrimary,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.textOnPrimary,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              const HomeSearchBar(onPurpleBackground: true),
            ],
          ),
        ),
      ),
    );
  }
}
