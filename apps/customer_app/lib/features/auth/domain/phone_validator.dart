// feature: auth | layer: domain

/// Indian mobile number validation and formatting (+91).
abstract final class PhoneValidator {
  static final RegExp _indianMobile = RegExp(r'^[6-9]\d{9}$');
  static final RegExp _e164Indian = RegExp(r'^\+91[6-9]\d{9}$');

  static String normalizeDigits(String input) {
    return input.replaceAll(RegExp(r'\D'), '');
  }

  static bool isValidIndianMobile(String input) {
    return _indianMobile.hasMatch(normalizeDigits(input));
  }

  static bool isValidE164(String phone) {
    return _e164Indian.hasMatch(phone);
  }

  static String toE164(String digits) => '+91${normalizeDigits(digits)}';

  static String formatDisplay(String e164) {
    if (!_e164Indian.hasMatch(e164)) {
      return e164;
    }
    final number = e164.substring(3);
    return '+91 ${number.substring(0, 5)} ${number.substring(5)}';
  }
}
