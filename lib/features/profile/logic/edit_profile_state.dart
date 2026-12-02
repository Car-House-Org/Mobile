import 'package:equatable/equatable.dart';

enum EditProfileStatus { initial, saving, saved, failure }

class EditProfileState extends Equatable {
  const EditProfileState({
    this.avatarPath,
    this.selectedBirthDate,
    this.status = EditProfileStatus.initial,
    this.errorMessage,
  });

  final String? avatarPath;
  final DateTime? selectedBirthDate;
  final EditProfileStatus status;
  final String? errorMessage;

  EditProfileState copyWith({
    String? avatarPath,
    bool clearAvatar = false,
    DateTime? selectedBirthDate,
    EditProfileStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return EditProfileState(
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
      selectedBirthDate: selectedBirthDate ?? this.selectedBirthDate,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        avatarPath,
        selectedBirthDate,
        status,
        errorMessage,
      ];
}
