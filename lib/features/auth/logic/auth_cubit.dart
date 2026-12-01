import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:car_house_app/features/auth/logic/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    this.sessionCubit,
    MockAuthRepository? authRepository,
  })  : _authRepository = authRepository ?? MockAuthRepository.instance,
        super(const AuthState());

  final SessionCubit? sessionCubit;
  final MockAuthRepository _authRepository;

  static final RegExp _emailRegExp = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _phoneRegExp = RegExp(r'^\+?[0-9\s-]{8,15}$');
  static final RegExp _egyptianMobileDigitsRegExp = RegExp(
    r'^(10|11|12|15)[0-9]{8}$',
  );
  static final RegExp _upperCaseRegExp = RegExp(r'[A-Z]');
  static final RegExp _lowerCaseRegExp = RegExp(r'[a-z]');
  static final RegExp _digitRegExp = RegExp(r'[0-9]');
  static final RegExp _specialCharRegExp = RegExp(r'[^A-Za-z0-9]');

  void togglePasswordVisibility() {
    emit(state.copyWith(isPasswordObscured: !state.isPasswordObscured));
  }

  void updatePasswordStrength(String password) {
    final strength = calculatePasswordStrength(password);
    if (strength != state.passwordStrength) {
      emit(state.copyWith(passwordStrength: strength));
    }
  }

  void toggleTermsAgreement([bool? value]) {
    emit(
      state.copyWith(
        agreedToTerms: value ?? !state.agreedToTerms,
        status: AuthStatus.initial,
        clearError: true,
      ),
    );
  }

  void selectBirthDate(DateTime date) {
    emit(
      state.copyWith(
        selectedBirthDate: date,
        status: AuthStatus.initial,
        clearError: true,
      ),
    );
  }

  static PasswordStrength calculatePasswordStrength(String password) {
    if (password.isEmpty) {
      return PasswordStrength.empty;
    }

    var score = 0;
    if (password.length >= 8) {
      score++;
    }
    if (_upperCaseRegExp.hasMatch(password) &&
        _lowerCaseRegExp.hasMatch(password)) {
      score++;
    }
    if (_digitRegExp.hasMatch(password)) {
      score++;
    }
    if (_specialCharRegExp.hasMatch(password) || password.length >= 12) {
      score++;
    }

    if (score <= 1) {
      return PasswordStrength.weak;
    }
    if (score == 2) {
      return PasswordStrength.fair;
    }
    if (score == 3) {
      return PasswordStrength.good;
    }
    return PasswordStrength.strong;
  }

  static String? validateName(String? value, String fieldLabel) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldLabel is required';
    }
    if (value.trim().length < 2) {
      return 'Enter a valid ${fieldLabel.toLowerCase()}';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required';
    }
    if (!_emailRegExp.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? validateIdentifier(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Phone number or email is required';
    }
    if (!_emailRegExp.hasMatch(trimmed) && !_phoneRegExp.hasMatch(trimmed)) {
      return 'Enter a valid email or phone number';
    }
    return null;
  }

  static String? validateEgyptianPhoneDigits(String? value) {
    final digits = value?.trim() ?? '';
    if (digits.isEmpty) {
      return 'Phone number is required';
    }
    if (!_egyptianMobileDigitsRegExp.hasMatch(digits)) {
      return 'Enter a valid 10-digit Egyptian mobile number (10, 11, 12, or 15)';
    }
    return null;
  }

  static String? validatePassword(String? value, {bool isSignUp = false}) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    final minLength = isSignUp ? 8 : 6;
    if (value.length < minLength) {
      return 'Password must be at least $minLength characters';
    }
    return null;
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final user = await _authRepository.signIn(
        email: email,
        password: password,
      );
      if (isClosed) {
        return;
      }
      sessionCubit?.setAuthenticated(user);
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          authenticatedUser: user,
          clearError: true,
        ),
      );
    } on AuthException catch (e) {
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }

  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    if (!state.agreedToTerms) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: 'Please agree to the Terms & Parking Regulations.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final user = await _authRepository.signUp(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      );
      if (isClosed) {
        return;
      }
      sessionCubit?.setAuthenticated(user);
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          authenticatedUser: user,
          clearError: true,
        ),
      );
    } on AuthException catch (e) {
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }

  Future<void> completeProfile({required String phoneDigits}) async {
    final birthDate = state.selectedBirthDate;
    if (birthDate == null) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: 'Please select your date of birth.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final normalizedPhone = '+20${phoneDigits.trim()}';
      final updatedUser = await _authRepository.completeProfile(
        phoneNumber: normalizedPhone,
        dateOfBirth: birthDate,
      );
      if (isClosed) {
        return;
      }
      sessionCubit?.updateUser(updatedUser);
      emit(
        state.copyWith(
          status: AuthStatus.profileCompleted,
          authenticatedUser: updatedUser,
          clearError: true,
        ),
      );
    } on AuthException catch (e) {
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }

  Future<void> sendResetCode({required String identifier}) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (isClosed) {
      return;
    }
    emit(state.copyWith(status: AuthStatus.resetCodeSent));
  }
}
