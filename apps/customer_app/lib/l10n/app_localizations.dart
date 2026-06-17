import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('te'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Quick Service Hub'**
  String get appName;

  /// No description provided for @brandName.
  ///
  /// In en, this message translates to:
  /// **'V SOLVE HUB'**
  String get brandName;

  /// No description provided for @brandTagline.
  ///
  /// In en, this message translates to:
  /// **'ONE APP, ALL SOLUTIONS'**
  String get brandTagline;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Skilled workers, right at your doorstep'**
  String get appTagline;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Quick Service Hub'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number to get started'**
  String get loginSubtitle;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'10-digit number'**
  String get phoneHint;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your mobile number'**
  String get phoneRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit Indian mobile number'**
  String get phoneInvalid;

  /// No description provided for @countryCode.
  ///
  /// In en, this message translates to:
  /// **'+91'**
  String get countryCode;

  /// No description provided for @sendOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtpButton;

  /// No description provided for @mockAuthHint.
  ///
  /// In en, this message translates to:
  /// **'Dev mode: use 9999999999 · OTP 123456'**
  String get mockAuthHint;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to your phone'**
  String get otpSubtitle;

  /// No description provided for @verifyOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get verifyOtpButton;

  /// No description provided for @otpResend.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get otpResend;

  /// No description provided for @otpResendTimer.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP in {seconds}s'**
  String otpResendTimer(Object seconds);

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search for services...'**
  String get searchPlaceholder;

  /// No description provided for @searchButton.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchButton;

  /// No description provided for @heroBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'ALL SERVICES AT YOUR FINGERTIPS'**
  String get heroBannerTitle;

  /// No description provided for @heroBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Book trusted professionals near you'**
  String get heroBannerSubtitle;

  /// No description provided for @quickServices.
  ///
  /// In en, this message translates to:
  /// **'Quick Services'**
  String get quickServices;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @viewAllArrow.
  ///
  /// In en, this message translates to:
  /// **'View All →'**
  String get viewAllArrow;

  /// No description provided for @viewAsCategories.
  ///
  /// In en, this message translates to:
  /// **'View as Categories'**
  String get viewAsCategories;

  /// No description provided for @viewAsGrid.
  ///
  /// In en, this message translates to:
  /// **'View as Grid'**
  String get viewAsGrid;

  /// No description provided for @ourServices.
  ///
  /// In en, this message translates to:
  /// **'Our Services'**
  String get ourServices;

  /// No description provided for @ourServicesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All Services at your fingertips'**
  String get ourServicesSubtitle;

  /// No description provided for @whyChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Why Choose V Solve Hub?'**
  String get whyChooseTitle;

  /// No description provided for @categoryVehicle.
  ///
  /// In en, this message translates to:
  /// **'1. VEHICLE SERVICES'**
  String get categoryVehicle;

  /// No description provided for @categoryHomeProperty.
  ///
  /// In en, this message translates to:
  /// **'2. HOME & PROPERTY SERVICES'**
  String get categoryHomeProperty;

  /// No description provided for @categoryLabourTechnical.
  ///
  /// In en, this message translates to:
  /// **'3. LABOUR & TECHNICAL SERVICES'**
  String get categoryLabourTechnical;

  /// No description provided for @categoryEventsCelebrations.
  ///
  /// In en, this message translates to:
  /// **'4. EVENTS & CELEBRATIONS'**
  String get categoryEventsCelebrations;

  /// No description provided for @categoryOtherServices.
  ///
  /// In en, this message translates to:
  /// **'5. OTHER SERVICES'**
  String get categoryOtherServices;

  /// No description provided for @categoryJobsBusiness.
  ///
  /// In en, this message translates to:
  /// **'6. JOBS & BUSINESS'**
  String get categoryJobsBusiness;

  /// No description provided for @serviceRideBooking.
  ///
  /// In en, this message translates to:
  /// **'Ride Booking'**
  String get serviceRideBooking;

  /// No description provided for @serviceRentals.
  ///
  /// In en, this message translates to:
  /// **'Rentals'**
  String get serviceRentals;

  /// No description provided for @serviceTaxiTravel.
  ///
  /// In en, this message translates to:
  /// **'Taxi & Travel'**
  String get serviceTaxiTravel;

  /// No description provided for @serviceVehicleRepair.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Repair'**
  String get serviceVehicleRepair;

  /// No description provided for @serviceRoadside.
  ///
  /// In en, this message translates to:
  /// **'Roadside Assistance'**
  String get serviceRoadside;

  /// No description provided for @serviceHomeServices.
  ///
  /// In en, this message translates to:
  /// **'Home Services'**
  String get serviceHomeServices;

  /// No description provided for @serviceEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get serviceEvents;

  /// No description provided for @serviceJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get serviceJobs;

  /// No description provided for @serviceBuySell.
  ///
  /// In en, this message translates to:
  /// **'Buy & Sell'**
  String get serviceBuySell;

  /// No description provided for @serviceVehicleDocs.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Docs & Insurance'**
  String get serviceVehicleDocs;

  /// No description provided for @servicePlumbing.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get servicePlumbing;

  /// No description provided for @serviceElectrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get serviceElectrical;

  /// No description provided for @serviceCarpentry.
  ///
  /// In en, this message translates to:
  /// **'Carpentry'**
  String get serviceCarpentry;

  /// No description provided for @serviceCleaning.
  ///
  /// In en, this message translates to:
  /// **'Home Cleaning'**
  String get serviceCleaning;

  /// No description provided for @servicePainting.
  ///
  /// In en, this message translates to:
  /// **'Painting'**
  String get servicePainting;

  /// No description provided for @serviceAppliance.
  ///
  /// In en, this message translates to:
  /// **'Appliance Repair'**
  String get serviceAppliance;

  /// No description provided for @servicePestControl.
  ///
  /// In en, this message translates to:
  /// **'Pest Control'**
  String get servicePestControl;

  /// No description provided for @serviceBeauty.
  ///
  /// In en, this message translates to:
  /// **'Beauty & Wellness'**
  String get serviceBeauty;

  /// No description provided for @serviceLabour.
  ///
  /// In en, this message translates to:
  /// **'Labour'**
  String get serviceLabour;

  /// No description provided for @serviceMasonry.
  ///
  /// In en, this message translates to:
  /// **'Masonry'**
  String get serviceMasonry;

  /// No description provided for @serviceWelding.
  ///
  /// In en, this message translates to:
  /// **'Welding'**
  String get serviceWelding;

  /// No description provided for @serviceAc.
  ///
  /// In en, this message translates to:
  /// **'AC Service'**
  String get serviceAc;

  /// No description provided for @serviceFabrication.
  ///
  /// In en, this message translates to:
  /// **'Fabrication'**
  String get serviceFabrication;

  /// No description provided for @serviceVenueBooking.
  ///
  /// In en, this message translates to:
  /// **'Venue Booking'**
  String get serviceVenueBooking;

  /// No description provided for @serviceCatering.
  ///
  /// In en, this message translates to:
  /// **'Catering'**
  String get serviceCatering;

  /// No description provided for @serviceDecoration.
  ///
  /// In en, this message translates to:
  /// **'Decoration'**
  String get serviceDecoration;

  /// No description provided for @servicePhotography.
  ///
  /// In en, this message translates to:
  /// **'Photography'**
  String get servicePhotography;

  /// No description provided for @serviceDjMusic.
  ///
  /// In en, this message translates to:
  /// **'DJ & Music'**
  String get serviceDjMusic;

  /// No description provided for @serviceEventPlanning.
  ///
  /// In en, this message translates to:
  /// **'Event Planning'**
  String get serviceEventPlanning;

  /// No description provided for @servicePackersMovers.
  ///
  /// In en, this message translates to:
  /// **'Packers & Movers'**
  String get servicePackersMovers;

  /// No description provided for @serviceTutorsCoaching.
  ///
  /// In en, this message translates to:
  /// **'Tutors & Coaching'**
  String get serviceTutorsCoaching;

  /// No description provided for @serviceHealthBeauty.
  ///
  /// In en, this message translates to:
  /// **'Health & Beauty'**
  String get serviceHealthBeauty;

  /// No description provided for @serviceFitnessYoga.
  ///
  /// In en, this message translates to:
  /// **'Fitness & Yoga'**
  String get serviceFitnessYoga;

  /// No description provided for @servicePetServices.
  ///
  /// In en, this message translates to:
  /// **'Pet Services'**
  String get servicePetServices;

  /// No description provided for @serviceElderlyCare.
  ///
  /// In en, this message translates to:
  /// **'Elderly Care'**
  String get serviceElderlyCare;

  /// No description provided for @serviceJobSearch.
  ///
  /// In en, this message translates to:
  /// **'Job Search'**
  String get serviceJobSearch;

  /// No description provided for @servicePostJob.
  ///
  /// In en, this message translates to:
  /// **'Post a Job'**
  String get servicePostJob;

  /// No description provided for @serviceFreelancers.
  ///
  /// In en, this message translates to:
  /// **'Freelancers'**
  String get serviceFreelancers;

  /// No description provided for @serviceBusinessServices.
  ///
  /// In en, this message translates to:
  /// **'Business Services'**
  String get serviceBusinessServices;

  /// No description provided for @serviceDealsOffers.
  ///
  /// In en, this message translates to:
  /// **'Deals & Offers'**
  String get serviceDealsOffers;

  /// No description provided for @subtitleRide.
  ///
  /// In en, this message translates to:
  /// **'Bike, Auto, Car'**
  String get subtitleRide;

  /// No description provided for @subtitleRentals.
  ///
  /// In en, this message translates to:
  /// **'Cars & Bikes'**
  String get subtitleRentals;

  /// No description provided for @subtitleTaxi.
  ///
  /// In en, this message translates to:
  /// **'Outstation, Local'**
  String get subtitleTaxi;

  /// No description provided for @subtitleVehicleRepair.
  ///
  /// In en, this message translates to:
  /// **'Mechanic, Garage'**
  String get subtitleVehicleRepair;

  /// No description provided for @subtitleRoadside.
  ///
  /// In en, this message translates to:
  /// **'Tow, Flat Tyre'**
  String get subtitleRoadside;

  /// No description provided for @subtitleVehicleDocs.
  ///
  /// In en, this message translates to:
  /// **'RC, Insurance'**
  String get subtitleVehicleDocs;

  /// No description provided for @subtitlePlumbing.
  ///
  /// In en, this message translates to:
  /// **'Leaks, pipes, taps'**
  String get subtitlePlumbing;

  /// No description provided for @subtitleElectrical.
  ///
  /// In en, this message translates to:
  /// **'Wiring, switches'**
  String get subtitleElectrical;

  /// No description provided for @subtitleCarpentry.
  ///
  /// In en, this message translates to:
  /// **'Furniture, doors'**
  String get subtitleCarpentry;

  /// No description provided for @subtitleCleaning.
  ///
  /// In en, this message translates to:
  /// **'Deep home clean'**
  String get subtitleCleaning;

  /// No description provided for @subtitlePainting.
  ///
  /// In en, this message translates to:
  /// **'Interior, exterior'**
  String get subtitlePainting;

  /// No description provided for @subtitlePestControl.
  ///
  /// In en, this message translates to:
  /// **'Safe pest removal'**
  String get subtitlePestControl;

  /// No description provided for @subtitleAppliance.
  ///
  /// In en, this message translates to:
  /// **'AC, fridge, TV'**
  String get subtitleAppliance;

  /// No description provided for @subtitleBeauty.
  ///
  /// In en, this message translates to:
  /// **'Salon, spa, wellness'**
  String get subtitleBeauty;

  /// No description provided for @subtitleLabour.
  ///
  /// In en, this message translates to:
  /// **'Daily wage help'**
  String get subtitleLabour;

  /// No description provided for @subtitleMasonry.
  ///
  /// In en, this message translates to:
  /// **'Brick, cement work'**
  String get subtitleMasonry;

  /// No description provided for @subtitleWelding.
  ///
  /// In en, this message translates to:
  /// **'Gate, grill work'**
  String get subtitleWelding;

  /// No description provided for @subtitleAc.
  ///
  /// In en, this message translates to:
  /// **'Install, service'**
  String get subtitleAc;

  /// No description provided for @subtitleFabrication.
  ///
  /// In en, this message translates to:
  /// **'Metal, steel work'**
  String get subtitleFabrication;

  /// No description provided for @subtitleVenueBooking.
  ///
  /// In en, this message translates to:
  /// **'Halls, lawns'**
  String get subtitleVenueBooking;

  /// No description provided for @subtitleCatering.
  ///
  /// In en, this message translates to:
  /// **'Food, buffet'**
  String get subtitleCatering;

  /// No description provided for @subtitleDecoration.
  ///
  /// In en, this message translates to:
  /// **'Flowers, lights'**
  String get subtitleDecoration;

  /// No description provided for @subtitlePhotography.
  ///
  /// In en, this message translates to:
  /// **'Photo, video'**
  String get subtitlePhotography;

  /// No description provided for @subtitleDjMusic.
  ///
  /// In en, this message translates to:
  /// **'DJ, live band'**
  String get subtitleDjMusic;

  /// No description provided for @subtitleEventPlanning.
  ///
  /// In en, this message translates to:
  /// **'Full event help'**
  String get subtitleEventPlanning;

  /// No description provided for @subtitlePackersMovers.
  ///
  /// In en, this message translates to:
  /// **'Home relocation'**
  String get subtitlePackersMovers;

  /// No description provided for @subtitleTutorsCoaching.
  ///
  /// In en, this message translates to:
  /// **'Home tuition'**
  String get subtitleTutorsCoaching;

  /// No description provided for @subtitleHealthBeauty.
  ///
  /// In en, this message translates to:
  /// **'Salon, wellness'**
  String get subtitleHealthBeauty;

  /// No description provided for @subtitleFitnessYoga.
  ///
  /// In en, this message translates to:
  /// **'Trainer, classes'**
  String get subtitleFitnessYoga;

  /// No description provided for @subtitlePetServices.
  ///
  /// In en, this message translates to:
  /// **'Grooming, vet'**
  String get subtitlePetServices;

  /// No description provided for @subtitleElderlyCare.
  ///
  /// In en, this message translates to:
  /// **'Nurse, attendant'**
  String get subtitleElderlyCare;

  /// No description provided for @subtitleJobSearch.
  ///
  /// In en, this message translates to:
  /// **'Find local jobs'**
  String get subtitleJobSearch;

  /// No description provided for @subtitlePostJob.
  ///
  /// In en, this message translates to:
  /// **'Hire workers'**
  String get subtitlePostJob;

  /// No description provided for @subtitleFreelancers.
  ///
  /// In en, this message translates to:
  /// **'Skilled freelancers'**
  String get subtitleFreelancers;

  /// No description provided for @subtitleBusinessServices.
  ///
  /// In en, this message translates to:
  /// **'GST, accounts'**
  String get subtitleBusinessServices;

  /// No description provided for @subtitleBuySell.
  ///
  /// In en, this message translates to:
  /// **'Local marketplace'**
  String get subtitleBuySell;

  /// No description provided for @subtitleDealsOffers.
  ///
  /// In en, this message translates to:
  /// **'Discounts, coupons'**
  String get subtitleDealsOffers;

  /// No description provided for @promoRentals.
  ///
  /// In en, this message translates to:
  /// **'Best Deals On Rentals'**
  String get promoRentals;

  /// No description provided for @promoRoadside.
  ///
  /// In en, this message translates to:
  /// **'Emergency Roadside Assistance'**
  String get promoRoadside;

  /// No description provided for @promoVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified Professionals'**
  String get promoVerified;

  /// No description provided for @bookNow.
  ///
  /// In en, this message translates to:
  /// **'Book Now'**
  String get bookNow;

  /// No description provided for @getHelp.
  ///
  /// In en, this message translates to:
  /// **'Get Help'**
  String get getHelp;

  /// No description provided for @trustVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified Professionals'**
  String get trustVerified;

  /// No description provided for @trustPricing.
  ///
  /// In en, this message translates to:
  /// **'Affordable Pricing'**
  String get trustPricing;

  /// No description provided for @trustSupport.
  ///
  /// In en, this message translates to:
  /// **'Quick Support'**
  String get trustSupport;

  /// No description provided for @trustPayments.
  ///
  /// In en, this message translates to:
  /// **'Secure Payments'**
  String get trustPayments;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navBookings.
  ///
  /// In en, this message translates to:
  /// **'My Bookings'**
  String get navBookings;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'te'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
