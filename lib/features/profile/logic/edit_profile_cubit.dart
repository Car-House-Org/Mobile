import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/features/auth/data/models/user_model.dart';
import 'package:car_house_app/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:car_house_app/features/profile/logic/edit_profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit({
    required this.sessionCubit,
    required UserModel initialUser,
    MockAuthRepository? authRepository,
  })  : _authRepository = authRepository ?? MockAuthRepository.instance,
        super(
          EditProfileState(
            avatarPath: initialUser.avatarPath,
            selectedBirthDate: initialUser.dateOfBirth,
          ),
        );

  final SessionCubit sessionCubit;
  final MockAuthRepository _authRepository;

  void setAvatarPath(String path) {
    emit(state.copyWith(avatarPath: path, clearError: true));
  }

  void removeAvatar() {
    emit(state.copyWith(clearAvatar: true, clearError: true));
  }

  void selectBirthDate(DateTime date) {
    emit(state.copyWith(selectedBirthDate: date, clearError: true));
  }

  Future<void> saveChanges({
    required String firstName,
    required String lastName,
    required String phoneDigits,
  }) async {
    final birthDate = state.selectedBirthDate;
    if (birthDate == null) {
      emit(
        state.copyWith(
          status: EditProfileStatus.failure,
          errorMessage: 'Please select your date of birth.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: EditProfileStatus.saving, clearError: true));
    try {
      final normalizedPhone = '+20${phoneDigits.trim()}';
      final updatedUser = await _authRepository.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phoneNumber: normalizedPhone,
        dateOfBirth: birthDate,
        avatarPath: state.avatarPath,
        clearAvatar: state.avatarPath == null,
      );
      if (isClosed) {
        return;
      }
      sessionCubit.updateUser(updatedUser);
      emit(state.copyWith(status: EditProfileStatus.saved));
    } on AuthException catch (e) {
      if (isClosed) {
        return;
      }
      emit(
        state.copyWith(
          status: EditProfileStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }
}
