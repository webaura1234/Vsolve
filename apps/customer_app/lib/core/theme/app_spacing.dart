// feature: core | layer: theme

/// Spacing tokens — 4pt grid system.
abstract final class AppSpacing {
  // TODO(token): base unit multiplier
  static const double unit = 4;

  static const double xxs = unit; // 4
  static const double xs = unit * 2; // 8
  static const double sm = unit * 3; // 12
  static const double md = unit * 4; // 16
  static const double lg = unit * 5; // 20
  static const double xl = unit * 6; // 24
  static const double xxl = unit * 8; // 32
  static const double xxxl = unit * 10; // 40

  // TODO(token): screen horizontal padding
  static const double screenPaddingH = md;

  // TODO(token): screen vertical padding
  static const double screenPaddingV = md;

  // TODO(token): card internal padding
  static const double cardPadding = md;

  // TODO(token): gap between grid items
  static const double gridGap = sm;

  // TODO(token): bottom nav safe area offset
  static const double bottomNavHeight = 64;

  // TODO(token): primary CTA button height
  static const double buttonHeight = 52;

  // TODO(token): input field height
  static const double inputHeight = 52;

  // TODO(token): border radius — small
  static const double radiusSm = 8;

  // TODO(token): border radius — medium
  static const double radiusMd = 12;

  // TODO(token): border radius — large
  static const double radiusLg = 16;
}
