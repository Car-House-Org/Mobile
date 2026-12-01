import 'package:car_house_app/features/auth/data/models/user_model.dart';
import 'package:equatable/equatable.dart';

sealed class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => [];
}

final class SessionGuest extends SessionState {
  const SessionGuest();
}

final class SessionAuthenticated extends SessionState {
  const SessionAuthenticated(this.user);

  final UserModel user;

  @override
  List<Object?> get props => [user];
}
