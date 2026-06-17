// feature: home | layer: presentation

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/home_models.dart';
import '../utils/home_l10n.dart';
import 'service_icon_tile.dart';

/// 5-column quick services grid matching the reference design.
class QuickServicesGrid extends StatelessWidget {
  const QuickServicesGrid({
    required this.services,
    this.onViewCategories,
    super.key,
  });

  final List<ServiceItem> services;
  final VoidCallback? onViewCategories;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        0,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.quickServices,
                style: AppTextStyles.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              InkWell(
                onTap: onViewCategories,
                child: Text(
                  l10n.viewAllArrow,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.xxs,
              childAspectRatio: 0.68,
            ),
            itemCount: services.length,
            itemBuilder: (context, index) {
              final service = services[index];
              return ServiceIconTile(
                label: homeLabel(l10n, service.labelKey),
                icon: service.icon,
                iconColor: service.iconColor,
                iconBackground: service.iconBackground,
                compact: true,
              );
            },
          ),
        ],
      ),
    );
  }
}
