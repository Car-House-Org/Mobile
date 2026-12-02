import 'package:car_house_app/core/models/ticket_status.dart';
import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  const UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    this.phoneNumber,
    this.dateOfBirth,
    this.avatarPath,
    this.ticketStatus = TicketStatus.none,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String? phoneNumber;
  final DateTime? dateOfBirth;
  final String? avatarPath;
  final TicketStatus ticketStatus;

  String get fullName => '$firstName $lastName';

  String get initials {
    final first = firstName.trim().isNotEmpty ? firstName.trim()[0] : '';
    final last = lastName.trim().isNotEmpty ? lastName.trim()[0] : '';
    final combined = '$first$last'.toUpperCase();
    return combined.isEmpty ? 'U' : combined;
  }

  bool get isProfileComplete =>
      phoneNumber != null && phoneNumber!.isNotEmpty && dateOfBirth != null;

  UserModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? password,
    String? phoneNumber,
    DateTime? dateOfBirth,
    String? avatarPath,
    bool clearAvatar = false,
    TicketStatus? ticketStatus,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      password: password ?? this.password,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
      ticketStatus: ticketStatus ?? this.ticketStatus,
    );
  }

  @override
  List<Object?> get props => [
        id,
        firstName,
        lastName,
        email,
        password,
        phoneNumber,
        dateOfBirth,
        avatarPath,
        ticketStatus,
      ];
}
