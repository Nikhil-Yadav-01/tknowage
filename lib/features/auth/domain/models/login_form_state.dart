/// State model representing form inputs and state for login.
class LoginFormState {
  final String usernameOrEmail;
  final String password;
  final bool obscurePassword;
  final bool isLoading;
  final String? errorMessage;
  final Map<String, String> fieldErrors;

  const LoginFormState({
    this.usernameOrEmail = '',
    this.password = '',
    this.obscurePassword = true,
    this.isLoading = false,
    this.errorMessage,
    this.fieldErrors = const {},
  });

  bool get canLogin =>
      usernameOrEmail.trim().isNotEmpty && password.isNotEmpty && !isLoading;

  bool get isEmail => usernameOrEmail.contains('@');

  /// Looks up a field-specific backend validation error across common server keys.
  String? errorFor(String field) {
    final normalized = field.toLowerCase();
    for (final entry in fieldErrors.entries) {
      if (entry.key.toLowerCase() == normalized) {
        return entry.value;
      }
    }
    if (normalized == 'usernameoremail' || normalized == 'emailormobile') {
      return errorForAlias(['emailormobile', 'email', 'mobile', 'username']);
    }
    return null;
  }

  String? errorForAlias(List<String> keys) {
    for (final key in keys) {
      final exact = fieldErrors[key.toLowerCase()];
      if (exact != null && exact.isNotEmpty) return exact;
    }
    return null;
  }

  LoginFormState copyWith({
    String? usernameOrEmail,
    String? password,
    bool? obscurePassword,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    Map<String, String>? fieldErrors,
  }) {
    return LoginFormState(
      usernameOrEmail: usernameOrEmail ?? this.usernameOrEmail,
      password: password ?? this.password,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      fieldErrors: fieldErrors ?? (clearError ? const {} : this.fieldErrors),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoginFormState &&
          runtimeType == other.runtimeType &&
          usernameOrEmail == other.usernameOrEmail &&
          password == other.password &&
          obscurePassword == other.obscurePassword &&
          isLoading == other.isLoading &&
          errorMessage == other.errorMessage &&
          fieldErrors.length == other.fieldErrors.length;

  @override
  int get hashCode =>
      usernameOrEmail.hashCode ^
      password.hashCode ^
      obscurePassword.hashCode ^
      isLoading.hashCode ^
      errorMessage.hashCode ^
      fieldErrors.hashCode;
}
