// feature: home | layer: domain

import 'package:flutter/material.dart';

/// A single service offering shown in grids or horizontal lists.
class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.labelKey,
    this.subtitleKey,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    this.isAvailable = true,
  });

  final String id;
  final String labelKey;
  final String? subtitleKey;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final bool isAvailable;
}

/// Grouped services under a category heading.
class ServiceCategoryGroup {
  const ServiceCategoryGroup({
    required this.titleKey,
    required this.services,
    required this.icon,
  });

  final String titleKey;
  final List<ServiceItem> services;
  final IconData icon;
}

/// Promotional card in the horizontal promo row.
class PromoCard {
  const PromoCard({
    required this.titleKey,
    required this.buttonKey,
    required this.backgroundColor,
    required this.buttonColor,
    required this.icon,
    required this.iconColor,
  });

  final String titleKey;
  final String buttonKey;
  final Color backgroundColor;
  final Color buttonColor;
  final IconData icon;
  final Color iconColor;
}

/// Trust signal in the "Why Choose" section.
class TrustFeature {
  const TrustFeature({
    required this.labelKey,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });

  final String labelKey;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
}

/// Home screen data payload.
class HomeData {
  const HomeData({
    required this.location,
    required this.walletBalance,
    required this.quickServices,
    required this.promoCards,
    required this.trustFeatures,
    required this.categoryGroups,
  });

  final String location;
  final String walletBalance;
  final List<ServiceItem> quickServices;
  final List<PromoCard> promoCards;
  final List<TrustFeature> trustFeatures;
  final List<ServiceCategoryGroup> categoryGroups;
}
