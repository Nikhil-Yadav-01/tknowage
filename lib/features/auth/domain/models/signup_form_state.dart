import '../../../../core/utils/app_validators.dart';

/// Pure Dart domain model representing user registration form state across 5 steps.
class SignupFormState {
  final int currentStep;
  final String fullName;
  final String mobile;
  final String email;
  final DateTime? dob;
  final String gender;

  final String password;
  final String confirmPassword;
  final int? roleId;
  final String userType;
  final String address;
  final String city;
  final String stateName;
  final String pincode;
  final String referralCode;
  final bool? isReferralValid;
  final String? referralMessage;
  final bool isCheckingReferral;

  final double? latitude;
  final double? longitude;
  final String locationSearchText;
  final bool isLocating;
  final bool isSearching;
  final List<String> locationMissingFields;

  final Set<String> selectedCategories;
  final Set<String> selectedLanguages;
  final String readingHabit;

  final bool pushNotifications;
  final bool emailNewsletters;
  final bool whatsAppUpdates;

  final bool isSubmitting;
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final String? errorMessage;
  final Map<String, String> fieldErrors;

  const SignupFormState({
    this.currentStep = 1,
    this.fullName = '',
    this.mobile = '',
    this.email = '',
    this.dob,
    this.gender = '',
    this.password = '',
    this.confirmPassword = '',
    this.roleId = 1,
    this.userType = 'Reader',
    this.address = '',
    this.city = '',
    this.stateName = '',
    this.pincode = '',
    this.referralCode = '',
    this.isReferralValid,
    this.referralMessage,
    this.isCheckingReferral = false,
    this.latitude,
    this.longitude,
    this.locationSearchText = '',
    this.isLocating = false,
    this.isSearching = false,
    this.locationMissingFields = const [],
    this.selectedCategories = const <String>{},
    this.selectedLanguages = const <String>{'English'},
    this.readingHabit = 'Both',
    this.pushNotifications = true,
    this.emailNewsletters = false,
    this.whatsAppUpdates = true,
    this.isSubmitting = false,
    this.obscurePassword = true,
    this.obscureConfirmPassword = true,
    this.errorMessage,
    this.fieldErrors = const {},
  });

  bool get isLastStep => currentStep == 5;

  String get normalizedMobile => AppValidators.normalizeMobile10Digits(mobile);

  bool get hasCoordinates => latitude != null && longitude != null;

  bool get isStep1Valid {
    return AppValidators.fullName(fullName) == null &&
        AppValidators.indianMobile(mobile) == null &&
        AppValidators.email(email) == null &&
        dob != null;
  }

  bool get isStep2Valid {
    return password.length >= 8 &&
        confirmPassword == password &&
        (roleId != null || userType.trim().isNotEmpty) &&
        address.trim().isNotEmpty &&
        city.trim().isNotEmpty &&
        stateName.trim().isNotEmpty &&
        AppValidators.pincode(pincode) == null;
  }

  bool get isStep4Valid => latitude != null && longitude != null;

  /// Looks up a field-specific backend error mapped from ASP.NET validation payloads.
  String? errorFor(String field) {
    return fieldErrors[field.toLowerCase()];
  }

  /// Looks up the first matching backend error across alias [keys] (case-insensitive).
  String? firstErrorFor(List<String> keys) {
    for (final key in keys) {
      final value = fieldErrors[key.toLowerCase()];
      if (value != null && value.trim().isNotEmpty) return value;
    }
    return null;
  }

  /// Lists any mandatory fields missing prior to final submission.
  List<String> get missingRegistrationFields {
    final missing = <String>[];
    if (AppValidators.fullName(fullName) != null) missing.add('Full Name');
    if (AppValidators.indianMobile(mobile) != null) {
      missing.add('10-digit Mobile Number');
    }
    if (AppValidators.email(email) != null) missing.add('Email Address');
    if (dob == null) missing.add('Date of Birth');
    if (password.length < 8) missing.add('Password');
    if (confirmPassword != password) missing.add('Confirm Password');
    if (roleId == null && userType.trim().isEmpty) missing.add('User Role');
    if (address.trim().isEmpty) missing.add('Street / House Address');
    if (city.trim().isEmpty) missing.add('City');
    if (stateName.trim().isEmpty) missing.add('State');
    if (AppValidators.pincode(pincode) != null) missing.add('6-digit Pincode');
    return missing;
  }

  String get formattedDob {
    if (dob == null) return '';
    final String day = dob!.day.toString().padLeft(2, '0');
    final String month = dob!.month.toString().padLeft(2, '0');
    return '$day/$month/${dob!.year}';
  }

  String get stepTitle {
    switch (currentStep) {
      case 1:
        return 'Personal Details';
      case 2:
        return 'Account & Address';
      case 3:
        return 'Preferences';
      case 4:
        return 'Location';
      case 5:
        return 'Completed';
      default:
        return '';
    }
  }

  SignupFormState copyWith({
    int? currentStep,
    String? fullName,
    String? mobile,
    String? email,
    DateTime? dob,
    String? gender,
    String? password,
    String? confirmPassword,
    int? roleId,
    bool clearRoleId = false,
    String? userType,
    String? address,
    String? city,
    String? stateName,
    String? pincode,
    String? referralCode,
    bool? isReferralValid,
    bool clearReferralStatus = false,
    String? referralMessage,
    bool? isCheckingReferral,
    double? latitude,
    double? longitude,
    bool clearCoordinates = false,
    String? locationSearchText,
    bool? isLocating,
    bool? isSearching,
    List<String>? locationMissingFields,
    Set<String>? selectedCategories,
    Set<String>? selectedLanguages,
    String? readingHabit,
    bool? pushNotifications,
    bool? emailNewsletters,
    bool? whatsAppUpdates,
    bool? isSubmitting,
    bool? obscurePassword,
    bool? obscureConfirmPassword,
    String? errorMessage,
    Map<String, String>? fieldErrors,
  }) {
    return SignupFormState(
      currentStep: currentStep ?? this.currentStep,
      fullName: fullName ?? this.fullName,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      roleId: clearRoleId ? null : (roleId ?? this.roleId),
      userType: userType ?? this.userType,
      address: address ?? this.address,
      city: city ?? this.city,
      stateName: stateName ?? this.stateName,
      pincode: pincode ?? this.pincode,
      referralCode: referralCode ?? this.referralCode,
      isReferralValid: clearReferralStatus
          ? null
          : (isReferralValid ?? this.isReferralValid),
      referralMessage: clearReferralStatus
          ? null
          : (referralMessage ?? this.referralMessage),
      isCheckingReferral: isCheckingReferral ?? this.isCheckingReferral,
      latitude: clearCoordinates ? null : (latitude ?? this.latitude),
      longitude: clearCoordinates ? null : (longitude ?? this.longitude),
      locationSearchText: locationSearchText ?? this.locationSearchText,
      isLocating: isLocating ?? this.isLocating,
      isSearching: isSearching ?? this.isSearching,
      locationMissingFields:
          locationMissingFields ?? this.locationMissingFields,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      selectedLanguages: selectedLanguages ?? this.selectedLanguages,
      readingHabit: readingHabit ?? this.readingHabit,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      emailNewsletters: emailNewsletters ?? this.emailNewsletters,
      whatsAppUpdates: whatsAppUpdates ?? this.whatsAppUpdates,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      obscureConfirmPassword:
          obscureConfirmPassword ?? this.obscureConfirmPassword,
      errorMessage: errorMessage,
      fieldErrors: fieldErrors ?? this.fieldErrors,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentStep': currentStep,
      'fullName': fullName,
      'mobile': mobile,
      'email': email,
      'dob': dob?.toIso8601String(),
      'gender': gender,
      'roleId': roleId,
      'userType': userType,
      'address': address,
      'city': city,
      'stateName': stateName,
      'pincode': pincode,
      'referralCode': referralCode,
      'latitude': latitude,
      'longitude': longitude,
      'locationSearchText': locationSearchText,
      'selectedCategories': selectedCategories.toList(),
      'selectedLanguages': selectedLanguages.toList(),
      'readingHabit': readingHabit,
      'pushNotifications': pushNotifications,
      'emailNewsletters': emailNewsletters,
      'whatsAppUpdates': whatsAppUpdates,
      'isSubmitting': isSubmitting,
      'obscurePassword': obscurePassword,
      'obscureConfirmPassword': obscureConfirmPassword,
      'errorMessage': errorMessage,
    };
  }

  factory SignupFormState.fromJson(Map<String, dynamic> json) {
    return SignupFormState(
      currentStep: json['currentStep'] as int? ?? 1,
      fullName: json['fullName'] as String? ?? '',
      mobile: json['mobile'] as String? ?? '',
      email: json['email'] as String? ?? '',
      dob: json['dob'] != null
          ? DateTime.tryParse(json['dob'] as String)
          : null,
      gender: json['gender'] as String? ?? '',
      password: '',
      confirmPassword: '',
      roleId: (json['roleId'] as num?)?.toInt() ?? 1,
      userType: json['userType'] as String? ?? 'Reader',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      stateName: json['stateName'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
      referralCode: json['referralCode'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      locationSearchText: json['locationSearchText'] as String? ?? '',
      selectedCategories: (json['selectedCategories'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          const <String>{},
      selectedLanguages: (json['selectedLanguages'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toSet() ??
          const <String>{'English'},
      readingHabit: json['readingHabit'] as String? ?? 'Both',
      pushNotifications: json['pushNotifications'] as bool? ?? true,
      emailNewsletters: json['emailNewsletters'] as bool? ?? false,
      whatsAppUpdates: json['whatsAppUpdates'] as bool? ?? true,
      isSubmitting: json['isSubmitting'] as bool? ?? false,
      obscurePassword: json['obscurePassword'] as bool? ?? true,
      obscureConfirmPassword:
          json['obscureConfirmPassword'] as bool? ?? true,
      errorMessage: json['errorMessage'] as String?,
    );
  }
}
