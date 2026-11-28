/// Rule-by-rule evaluation result for live password strength indicators.
class PasswordRuleStatus {
  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasDigit;
  final bool hasSpecialChar;

  const PasswordRuleStatus({
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasLowercase,
    required this.hasDigit,
    required this.hasSpecialChar,
  });

  bool get isValid =>
      hasMinLength &&
      hasUppercase &&
      hasLowercase &&
      hasDigit &&
      hasSpecialChar;

  int get metCount => [
        hasMinLength,
        hasUppercase,
        hasLowercase,
        hasDigit,
        hasSpecialChar,
      ].where((met) => met).length;
}

/// Centralized Form Input Validation & Normalization Utilities across T9A.
class AppValidators {
  AppValidators._();

  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _indianMobile10Pattern = RegExp(r'^[6-9][0-9]{9}$');
  static final RegExp _namePattern = RegExp(r"^[A-Za-z][A-Za-z\s.'\-]{2,79}$");
  static final RegExp _pincodePattern = RegExp(r'^[1-9][0-9]{5}$');
  static final RegExp _otpPattern = RegExp(r'^[0-9]{6}$');
  static final RegExp _referralPattern = RegExp(r'^[A-Za-z0-9]{4,20}$');
  static final RegExp _panPattern = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');
  static final RegExp _ifscPattern = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');

  /// Normalizes a phone string into raw 10 digits where possible.
  /// Strips spaces/hyphens/parentheses and strips leading `+91` / `91` / `0` prefixes
  /// when followed by 10 digits.
  static String normalizeMobile10Digits(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 && digits.startsWith('91')) {
      return digits.substring(2);
    }
    if (digits.length == 11 && digits.startsWith('0')) {
      return digits.substring(1);
    }
    return digits;
  }

  /// Normalizes a login / OTP identifier (`emailOrMobile`):
  /// returns trimmed email if `@`/letters present, else raw 10-digit mobile.
  static String normalizeEmailOrMobile(String raw) {
    final trimmed = raw.trim();
    if (trimmed.contains('@') || RegExp(r'[A-Za-z]').hasMatch(trimmed)) {
      return trimmed;
    }
    return normalizeMobile10Digits(trimmed);
  }

  /// Masks a 10-digit Indian mobile cleanly for OTP screen display only.
  static String maskMobileForDisplay(String raw) {
    final digits = normalizeMobile10Digits(raw);
    if (digits.length == 10) {
      return '+91 ${digits.substring(0, 2)}XXX XXX${digits.substring(8)}';
    }
    return raw.trim();
  }

  /// Masks an email address cleanly for UI display.
  static String maskEmailForDisplay(String email) {
    final trimmed = email.trim();
    final atIndex = trimmed.indexOf('@');
    if (atIndex <= 1) return trimmed;
    final prefix = trimmed.substring(0, 2);
    return '$prefix***${trimmed.substring(atIndex)}';
  }

  /// Evaluates password rules individually for live UI checklist feedback.
  static PasswordRuleStatus evaluatePassword(String password) {
    return PasswordRuleStatus(
      hasMinLength: password.length >= 8,
      hasUppercase: RegExp(r'[A-Z]').hasMatch(password),
      hasLowercase: RegExp(r'[a-z]').hasMatch(password),
      hasDigit: RegExp(r'[0-9]').hasMatch(password),
      hasSpecialChar:
          RegExp(r'''[!@#$%^&*(),.?":{}|<>_\-\\\/\[\]=+;'\~]''').hasMatch(
        password,
      ),
    );
  }

  static String? required(
    String? value, [
    String message = 'This field is required',
  ]) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  static String? fullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your full name';
    }
    if (trimmed.length < 3) {
      return 'Enter at least 3 characters';
    }
    if (!_namePattern.hasMatch(trimmed)) {
      return 'Name can only contain letters, spaces, dots, or hyphens';
    }
    return null;
  }

  static String? email(
    String? value, [
    String message = 'Enter a valid email address',
  ]) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter email address';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return message;
    }
    return null;
  }

  /// Validates a strict 10-digit Indian mobile number (`^[6-9][0-9]{9}$`).
  static String? indianMobile(
    String? value, [
    String message = 'Enter a valid 10-digit mobile number',
  ]) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return 'Please enter your 10-digit mobile number';
    }
    final normalized = normalizeMobile10Digits(raw);
    if (!_indianMobile10Pattern.hasMatch(normalized)) {
      return message;
    }
    return null;
  }

  /// Validates general phone field inputs across other modules.
  static String? phone(
    String? value, [
    String message = 'Enter a valid phone number',
  ]) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    final phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');
    if (!phoneRegex.hasMatch(value.trim())) {
      return message;
    }
    return null;
  }

  /// Validates either an email address or a 10-digit Indian mobile number.
  static String? emailOrMobile(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email or 10-digit mobile number';
    }
    if (trimmed.contains('@') || RegExp(r'[A-Za-z]').hasMatch(trimmed)) {
      if (!_emailPattern.hasMatch(trimmed)) {
        return 'Enter a valid email address';
      }
      return null;
    }
    final normalized = normalizeMobile10Digits(trimmed);
    if (!_indianMobile10Pattern.hasMatch(normalized)) {
      return 'Enter a valid email or 10-digit mobile number';
    }
    return null;
  }

  static String? minLength(String? value, int minLen, [String? message]) {
    if (value == null || value.trim().length < minLen) {
      return message ?? 'Must be at least $minLen characters long';
    }
    return null;
  }

  static String? password(String? value, [int minLength = 6]) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < minLength) {
      return 'Password must be at least $minLength characters';
    }
    return null;
  }

  /// Strong password check aligned with live backend Identity rules.
  static String? strongPassword(String? value) {
    final pass = value ?? '';
    if (pass.isEmpty) {
      return 'Please enter password';
    }
    final status = evaluatePassword(pass);
    if (!status.hasMinLength) {
      return 'Password must be at least 8 characters';
    }
    if (!status.hasUppercase) {
      return 'Include at least 1 uppercase letter (A-Z)';
    }
    if (!status.hasLowercase) {
      return 'Include at least 1 lowercase letter (a-z)';
    }
    if (!status.hasDigit) {
      return 'Include at least 1 number (0-9)';
    }
    if (!status.hasSpecialChar) {
      return 'Include at least 1 special character (e.g. @, #, !)';
    }
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Please confirm password';
    }
    if (value != originalPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Parses `DD/MM/YYYY`, verifies calendar bounds, and checks age >= 13.
  static DateTime? parseDob(String raw) {
    final parts = raw.trim().split('/');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return parsed;
  }

  static String? dob(String? value, {DateTime? nowOverride}) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return 'Please select your date of birth';
    }
    final date = parseDob(raw);
    if (date == null) {
      return 'Enter a valid date in DD/MM/YYYY format';
    }
    final now = nowOverride ?? DateTime.now();
    if (date.isAfter(now)) {
      return 'Date of birth cannot be in the future';
    }
    final minAllowedDob = DateTime(now.year - 13, now.month, now.day);
    if (date.isAfter(minAllowedDob)) {
      return 'You must be at least 13 years old';
    }
    if (date.year < 1900) {
      return 'Enter a valid birth year';
    }
    return null;
  }

  static String? pincode(String? value) {
    final pin = value?.trim() ?? '';
    if (pin.isEmpty) {
      return 'Please enter pincode';
    }
    if (!_pincodePattern.hasMatch(pin)) {
      return 'Enter valid 6-digit pincode';
    }
    return null;
  }

  static String? otpCode(String? value) {
    final clean = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (!_otpPattern.hasMatch(clean)) {
      return 'Enter a valid 6-digit OTP';
    }
    return null;
  }

  static String? referralCode(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!_referralPattern.hasMatch(trimmed)) {
      return 'Referral code must be 4-20 letters or numbers';
    }
    return null;
  }

  static String? aadhaarNumber(String? value) {
    final clean = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (clean.length != 12) {
      return 'Enter a valid 12-digit Aadhaar number';
    }
    return null;
  }

  static String? panNumber(String? value) {
    final clean = (value ?? '').trim().toUpperCase();
    if (clean.isEmpty) {
      return 'Enter your 10-character PAN';
    }
    if (!_panPattern.hasMatch(clean)) {
      return 'Enter a valid 10-character PAN (e.g. ABCDE1234F)';
    }
    return null;
  }

  static String? ifscCode(String? value) {
    final clean = (value ?? '').trim().toUpperCase();
    if (clean.isEmpty) {
      return 'Enter IFSC code';
    }
    if (!_ifscPattern.hasMatch(clean)) {
      return 'Enter valid 11-character IFSC code (e.g. HDFC0001234)';
    }
    return null;
  }
}
