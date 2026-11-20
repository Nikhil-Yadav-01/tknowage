/// State model representing form inputs and state for login.
class LoginFormState {
  final String usernameOrEmail;
  final String password;
  final bool obscurePassword;
  final bool isLoading;
  final String? errorMessage;

  const LoginFormState({
    this.usernameOrEmail = '',
    this.password = '',
    this.obscurePassword = true,
    this.isLoading = false,
    this.errorMessage,
  });

  bool get canLogin =>
      usernameOrEmail.trim().isNotEmpty && password.isNotEmpty && !isLoading;

  bool get isEmail => usernameOrEmail.contains('@');

  LoginFormState copyWith({
    String? usernameOrEmail,
    String? password,
    bool? obscurePassword,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LoginFormState(
      usernameOrEmail: usernameOrEmail ?? this.usernameOrEmail,
      password: password ?? this.password,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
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
          errorMessage == other.errorMessage;

  @override
  int get hashCode =>
      usernameOrEmail.hashCode ^
      password.hashCode ^
      obscurePassword.hashCode ^
      isLoading.hashCode ^
      errorMessage.hashCode;
}
