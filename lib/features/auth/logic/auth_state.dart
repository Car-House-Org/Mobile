import 'package:car_house_app/features/auth/data/models/user_model.dart';
import 'package:equatable/equatable.dart';

enum PasswordStrength {
  empty,
  weak,
  fair,
  good,
  strong;

  int get level => index;

  String get label {
    switch (this) {
      case PasswordStrength.empty:
        return 'None';
      case PasswordStrength.weak:
        return 'Weak';
      case PasswordStrength.fair:
        return 'Fair';
      case PasswordStrength.good:
        return 'Good';
      case PasswordStrength.strong:
        return 'Strong';
    }
  }
}

enum AuthStatus {
  initial,
  loading,
  authenticated,
  profileCompleted,
  resetCodeSent,
  failure,
}

class AuthState extends Equatable {
  const AuthState({
    this.isPasswordObscured = true,
    this.passwordStrength = PasswordStrength.empty,
    this.agreedToTerms = false,
    this.selectedBirthDate,
    this.status = AuthStatus.initial,
    this.authenticatedUser,
    this.errorMessage,
  });

  final bool isPasswordObscured;
  final PasswordStrength passwordStrength;
  final bool agreedToTerms;
  final DateTime? selectedBirthDate;
  final AuthStatus status;
  final UserModel? authenticatedUser;
  final String? errorMessage;

  AuthState copyWith({
    bool? isPasswordObscured,
    PasswordStrength? passwordStrength,
    bool? agreedToTerms,
    DateTime? selectedBirthDate,
    AuthStatus? status,
    UserModel? authenticatedUser,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      isPasswordObscured: isPasswordObscured ?? this.isPasswordObscured,
      passwordStrength: passwordStrength ?? this.passwordStrength,
      agreedToTerms: agreedToTerms ?? this.agreedToTerms,
      selectedBirthDate: selectedBirthDate ?? this.selectedBirthDate,
      status: status ?? this.status,
      authenticatedUser: authenticatedUser ?? this.authenticatedUser,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isPasswordObscured,
        passwordStrength,
        agreedToTerms,
        selectedBirthDate,
        status,
        authenticatedUser,
        errorMessage,
      ];
}
