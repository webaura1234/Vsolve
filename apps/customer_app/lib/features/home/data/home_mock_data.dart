// feature: home | layer: data

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/home_models.dart';

/// Static home content until API integration.
abstract final class HomeMockData {
  static final HomeData data = HomeData(
    location: 'Hyderabad, Telangana',
    walletBalance: '₹1,250',
    quickServices: _quickServices,
    promoCards: _promoCards,
    trustFeatures: _trustFeatures,
    categoryGroups: _categoryGroups,
  );

  static final List<ServiceItem> _quickServices = [
    ServiceItem(
      id: 'ride',
      labelKey: 'serviceRideBooking',
      icon: Icons.two_wheeler,
      iconColor: AppColors.textOnPrimary,
      iconBackground: AppColors.iconPurple,
    ),
    ServiceItem(
      id: 'rentals',
      labelKey: 'serviceRentals',
      icon: Icons.directions_car_filled_outlined,
      iconColor: AppColors.textOnPrimary,
      iconBackground: AppColors.iconGreen,
    ),
    ServiceItem(
      id: 'taxi',
      labelKey: 'serviceTaxiTravel',
      icon: Icons.local_taxi,
      iconColor: AppColors.textOnPrimary,
      iconBackground: AppColors.iconOrange,
    ),
    ServiceItem(
      id: 'repair',
      labelKey: 'serviceVehicleRepair',
      icon: Icons.car_repair_outlined,
      iconColor: AppColors.textOnPrimary,
      iconBackground: AppColors.iconBlue,
    ),
    ServiceItem(
      id: 'roadside',
      labelKey: 'serviceRoadside',
      icon: Icons.warning_amber_rounded,
      iconColor: AppColors.textOnPrimary,
      iconBackground: AppColors.iconRed,
    ),
    ServiceItem(
      id: 'home_services',
      labelKey: 'serviceHomeServices',
      icon: Icons.home_repair_service_outlined,
      iconColor: AppColors.textOnPrimary,
      iconBackground: AppColors.iconYellow,
    ),
    ServiceItem(
      id: 'events',
      labelKey: 'serviceEvents',
      icon: Icons.celebration_outlined,
      iconColor: AppColors.textOnPrimary,
      iconBackground: AppColors.iconPink,
    ),
    ServiceItem(
      id: 'jobs',
      labelKey: 'serviceJobs',
      icon: Icons.work_outline,
      iconColor: AppColors.textOnPrimary,
      iconBackground: AppColors.iconTeal,
    ),
    ServiceItem(
      id: 'buy_sell',
      labelKey: 'serviceBuySell',
      icon: Icons.shopping_cart_outlined,
      iconColor: AppColors.textOnPrimary,
      iconBackground: AppColors.iconPurple,
    ),
    ServiceItem(
      id: 'view_all',
      labelKey: 'viewAll',
      icon: Icons.apps_rounded,
      iconColor: AppColors.primary,
      iconBackground: AppColors.surfaceVariant,
    ),
  ];

  static const List<PromoCard> _promoCards = [
    PromoCard(
      titleKey: 'promoRentals',
      buttonKey: 'bookNow',
      backgroundColor: AppColors.promoYellow,
      buttonColor: AppColors.warning,
      icon: Icons.directions_car_filled_outlined,
      iconColor: AppColors.warning,
    ),
    PromoCard(
      titleKey: 'promoRoadside',
      buttonKey: 'getHelp',
      backgroundColor: AppColors.promoPurple,
      buttonColor: AppColors.primary,
      icon: Icons.car_crash_outlined,
      iconColor: AppColors.primary,
    ),
    PromoCard(
      titleKey: 'promoVerified',
      buttonKey: 'bookNow',
      backgroundColor: AppColors.promoGreen,
      buttonColor: AppColors.success,
      icon: Icons.engineering_outlined,
      iconColor: AppColors.success,
    ),
  ];

  static const List<TrustFeature> _trustFeatures = [
    TrustFeature(
      labelKey: 'trustVerified',
      icon: Icons.verified_user_outlined,
      iconColor: AppColors.success,
      iconBackground: AppColors.iconGreen,
    ),
    TrustFeature(
      labelKey: 'trustPricing',
      icon: Icons.diamond_outlined,
      iconColor: AppColors.iconFgPink,
      iconBackground: AppColors.iconPink,
    ),
    TrustFeature(
      labelKey: 'trustSupport',
      icon: Icons.headset_mic_outlined,
      iconColor: AppColors.iconFgBlue,
      iconBackground: AppColors.iconBlue,
    ),
    TrustFeature(
      labelKey: 'trustPayments',
      icon: Icons.lock_outline,
      iconColor: AppColors.iconFgPurple,
      iconBackground: AppColors.iconPurple,
    ),
  ];

  static final List<ServiceCategoryGroup> _categoryGroups = [
    ServiceCategoryGroup(
      titleKey: 'categoryVehicle',
      icon: Icons.directions_car_filled_outlined,
      services: [
        _item('ride', 'serviceRideBooking', 'subtitleRide', Icons.two_wheeler,
            AppColors.iconFgPurple, AppColors.iconPurple),
        _item('rentals', 'serviceRentals', 'subtitleRentals',
            Icons.directions_car_filled_outlined, AppColors.iconFgGreen,
            AppColors.iconGreen),
        _item('taxi', 'serviceTaxiTravel', 'subtitleTaxi', Icons.local_taxi,
            AppColors.iconFgOrange, AppColors.iconOrange),
        _item('repair', 'serviceVehicleRepair', 'subtitleVehicleRepair',
            Icons.car_repair_outlined, AppColors.iconFgBlue, AppColors.iconBlue),
        _item('roadside', 'serviceRoadside', 'subtitleRoadside',
            Icons.warning_amber_rounded, AppColors.iconFgRed, AppColors.iconRed),
        _item('docs', 'serviceVehicleDocs', 'subtitleVehicleDocs',
            Icons.description_outlined, AppColors.iconFgTeal, AppColors.iconTeal),
      ],
    ),
    ServiceCategoryGroup(
      titleKey: 'categoryHomeProperty',
      icon: Icons.home_outlined,
      services: [
        _item('cleaning', 'serviceCleaning', 'subtitleCleaning',
            Icons.cleaning_services, AppColors.iconFgBlue, AppColors.iconBlue),
        _item('pest', 'servicePestControl', 'subtitlePestControl',
            Icons.pest_control, AppColors.iconFgRed, AppColors.iconRed),
        _item('plumbing', 'servicePlumbing', 'subtitlePlumbing', Icons.plumbing,
            AppColors.iconFgPurple, AppColors.iconPurple),
        _item('electrical', 'serviceElectrical', 'subtitleElectrical',
            Icons.electrical_services, AppColors.iconFgOrange,
            AppColors.iconOrange),
        _item('carpentry', 'serviceCarpentry', 'subtitleCarpentry',
            Icons.carpenter, AppColors.iconFgGreen, AppColors.iconGreen),
        _item('painting', 'servicePainting', 'subtitlePainting',
            Icons.format_paint, AppColors.iconFgPink, AppColors.iconPink),
      ],
    ),
    ServiceCategoryGroup(
      titleKey: 'categoryLabourTechnical',
      icon: Icons.construction_outlined,
      services: [
        _item('labour', 'serviceLabour', 'subtitleLabour', Icons.construction,
            AppColors.iconFgOrange, AppColors.iconOrange),
        _item('masonry', 'serviceMasonry', 'subtitleMasonry', Icons.foundation,
            AppColors.iconFgYellow, AppColors.iconYellow),
        _item('welding', 'serviceWelding', 'subtitleWelding',
            Icons.hardware_outlined, AppColors.iconFgRed, AppColors.iconRed),
        _item('fabrication', 'serviceFabrication', 'subtitleFabrication',
            Icons.precision_manufacturing_outlined, AppColors.iconFgPurple,
            AppColors.iconPurple),
        _item('ac', 'serviceAc', 'subtitleAc', Icons.ac_unit,
            AppColors.iconFgBlue, AppColors.iconBlue),
        _item('appliance', 'serviceAppliance', 'subtitleAppliance',
            Icons.build_circle_outlined, AppColors.iconFgTeal, AppColors.iconTeal),
      ],
    ),
    ServiceCategoryGroup(
      titleKey: 'categoryEventsCelebrations',
      icon: Icons.celebration_outlined,
      services: [
        _item('venue', 'serviceVenueBooking', 'subtitleVenueBooking',
            Icons.location_city_outlined, AppColors.iconFgPurple,
            AppColors.iconPurple),
        _item('catering', 'serviceCatering', 'subtitleCatering',
            Icons.restaurant_menu, AppColors.iconFgOrange, AppColors.iconOrange),
        _item('decoration', 'serviceDecoration', 'subtitleDecoration',
            Icons.celebration, AppColors.iconFgPink, AppColors.iconPink),
        _item('photography', 'servicePhotography', 'subtitlePhotography',
            Icons.camera_alt_outlined, AppColors.iconFgBlue, AppColors.iconBlue),
        _item('dj', 'serviceDjMusic', 'subtitleDjMusic',
            Icons.music_note_outlined, AppColors.iconFgTeal, AppColors.iconTeal),
        _item('planning', 'serviceEventPlanning', 'subtitleEventPlanning',
            Icons.event_note_outlined, AppColors.iconFgGreen, AppColors.iconGreen),
      ],
    ),
    ServiceCategoryGroup(
      titleKey: 'categoryOtherServices',
      icon: Icons.widgets_outlined,
      services: [
        _item('packers', 'servicePackersMovers', 'subtitlePackersMovers',
            Icons.local_shipping_outlined, AppColors.iconFgOrange,
            AppColors.iconOrange),
        _item('tutors', 'serviceTutorsCoaching', 'subtitleTutorsCoaching',
            Icons.school_outlined, AppColors.iconFgBlue, AppColors.iconBlue),
        _item('health', 'serviceHealthBeauty', 'subtitleHealthBeauty',
            Icons.spa_outlined, AppColors.iconFgPink, AppColors.iconPink),
        _item('fitness', 'serviceFitnessYoga', 'subtitleFitnessYoga',
            Icons.fitness_center, AppColors.iconFgGreen, AppColors.iconGreen),
        _item('pets', 'servicePetServices', 'subtitlePetServices',
            Icons.pets_outlined, AppColors.iconFgYellow, AppColors.iconYellow),
        _item('elderly', 'serviceElderlyCare', 'subtitleElderlyCare',
            Icons.elderly_outlined, AppColors.iconFgPurple, AppColors.iconPurple),
      ],
    ),
    ServiceCategoryGroup(
      titleKey: 'categoryJobsBusiness',
      icon: Icons.work_outline,
      services: [
        _item('job_search', 'serviceJobSearch', 'subtitleJobSearch',
            Icons.search_outlined, AppColors.iconFgBlue, AppColors.iconBlue),
        _item('post_job', 'servicePostJob', 'subtitlePostJob',
            Icons.post_add_outlined, AppColors.iconFgGreen, AppColors.iconGreen),
        _item('freelancers', 'serviceFreelancers', 'subtitleFreelancers',
            Icons.person_search_outlined, AppColors.iconFgOrange,
            AppColors.iconOrange),
        _item('business', 'serviceBusinessServices', 'subtitleBusinessServices',
            Icons.business_center_outlined, AppColors.iconFgPurple,
            AppColors.iconPurple),
        _item('buy_sell', 'serviceBuySell', 'subtitleBuySell',
            Icons.shopping_cart_outlined, AppColors.iconFgTeal, AppColors.iconTeal),
        _item('deals', 'serviceDealsOffers', 'subtitleDealsOffers',
            Icons.local_offer_outlined, AppColors.iconFgRed, AppColors.iconRed),
      ],
    ),
  ];

  static ServiceItem _item(
    String id,
    String labelKey,
    String subtitleKey,
    IconData icon,
    Color iconColor,
    Color iconBackground,
  ) {
    return ServiceItem(
      id: id,
      labelKey: labelKey,
      subtitleKey: subtitleKey,
      icon: icon,
      iconColor: iconColor,
      iconBackground: iconBackground,
    );
  }
}
