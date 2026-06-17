// feature: home | layer: presentation

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/home_provider.dart';
import '../widgets/home_content_skeleton.dart';
import '../widgets/home_hero_banner.dart';
import '../widgets/home_top_section.dart';
import '../widgets/promo_cards_row.dart';
import '../widgets/quick_services_grid.dart';
import '../widgets/service_categories_view.dart';
import '../widgets/why_choose_section.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _showCategories = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final homeState = ref.watch(homeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: homeState.when(
        loading: () => const Column(
          children: [
            HomeTopSection(walletBalance: '---', location: '...'),
            Expanded(child: HomeContentSkeleton()),
          ],
        ),
        error: (_, __) => Column(
          children: [
            const HomeTopSection(walletBalance: '---', location: '...'),
            Expanded(
              child: ErrorView(
                message: l10n.errorGeneric,
                retryLabel: l10n.retry,
                onRetry: () => ref.read(homeProvider.notifier).refresh(),
              ),
            ),
          ],
        ),
        data: (data) => Column(
          children: [
            HomeTopSection(
              walletBalance: data.walletBalance,
              location: data.location,
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => ref.read(homeProvider.notifier).refresh(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!_showCategories) ...[
                        const HomeHeroBanner(),
                        QuickServicesGrid(
                          services: data.quickServices,
                          onViewCategories: () =>
                              setState(() => _showCategories = true),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        PromoCardsRow(cards: data.promoCards),
                        const SizedBox(height: AppSpacing.xl),
                        WhyChooseSection(features: data.trustFeatures),
                      ] else
                        ServiceCategoriesView(
                          groups: data.categoryGroups,
                          onViewAsGrid: () =>
                              setState(() => _showCategories = false),
                        ),
                      const SizedBox(height: AppSpacing.xxxl),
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
