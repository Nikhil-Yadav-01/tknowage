/// Pure Dart domain model representing user registration form state across 5 steps.
class SignupFormState {
  final int currentStep;
  final String fullName;
  final String mobile;
  final String email;
  final DateTime? dob;

  final String password;
  final String confirmPassword;
  final String userType;
  final String city;
  final String stateName;
  final String pincode;

  final double? latitude;
  final double? longitude;
  final String locationSearchText;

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

  const SignupFormState({
    this.currentStep = 1,
    this.fullName = '',
    this.mobile = '',
    this.email = '',
    this.dob,
    this.password = '',
    this.confirmPassword = '',
    this.userType = 'Reader',
    this.city = '',
    this.stateName = '',
    this.pincode = '',
    this.latitude,
    this.longitude,
    this.locationSearchText = '48 Rue de Rivoli, Paris',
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
  });

  bool get isLastStep => currentStep == 5;

  bool get isStep1Valid {
    return fullName.trim().length >= 3 &&
        mobile.trim().length == 10 &&
        email.contains('@') &&
        dob != null;
  }

  bool get isStep2Valid {
    return password.length >= 8 &&
        confirmPassword == password &&
        city.trim().isNotEmpty &&
        stateName.trim().isNotEmpty &&
        pincode.trim().length == 6;
  }

  bool get isStep4Valid => latitude != null && longitude != null;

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
    String? password,
    String? confirmPassword,
    String? userType,
    String? city,
    String? stateName,
    String? pincode,
    double? latitude,
    double? longitude,
    String? locationSearchText,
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
  }) {
    return SignupFormState(
      currentStep: currentStep ?? this.currentStep,
      fullName: fullName ?? this.fullName,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      dob: dob ?? this.dob,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      userType: userType ?? this.userType,
      city: city ?? this.city,
      stateName: stateName ?? this.stateName,
      pincode: pincode ?? this.pincode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationSearchText: locationSearchText ?? this.locationSearchText,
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
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentStep': currentStep,
      'fullName': fullName,
      'mobile': mobile,
      'email': email,
      'dob': dob?.toIso8601String(),
      'userType': userType,
      'city': city,
      'stateName': stateName,
      'pincode': pincode,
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
      password: '',
      confirmPassword: '',
      userType: json['userType'] as String? ?? 'Reader',
      city: json['city'] as String? ?? '',
      stateName: json['stateName'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      locationSearchText:
          json['locationSearchText'] as String? ?? '48 Rue de Rivoli, Paris',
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
