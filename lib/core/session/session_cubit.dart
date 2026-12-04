import 'package:car_house_app/core/models/ticket_status.dart';
import 'package:car_house_app/core/session/session_state.dart';
import 'package:car_house_app/features/auth/data/models/user_model.dart';
import 'package:car_house_app/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SessionCubit extends Cubit<SessionState> {
  SessionCubit({MockAuthRepository? authRepository})
      : _authRepository = authRepository ?? MockAuthRepository.instance,
        super(const SessionGuest());

  final MockAuthRepository _authRepository;

  bool get isAuthenticated => state is SessionAuthenticated;

  UserModel? get currentUser {
    final current = state;
    if (current is SessionAuthenticated) {
      return current.user;
    }
    return null;
  }

  void setAuthenticated(UserModel user) {
    emit(SessionAuthenticated(user));
  }

  void updateUser(UserModel user) {
    emit(SessionAuthenticated(user));
  }

  void updateTicketStatus(TicketStatus status) {
    final user = currentUser;
    if (user == null) {
      return;
    }
    final synced = _authRepository.updateTicketStatus(user.id, status) ??
        user.copyWith(ticketStatus: status);
    emit(SessionAuthenticated(synced));
  }

  Future<void> logout() async {
    await _authRepository.logout();
    if (!isClosed) {
      emit(const SessionGuest());
    }
  }
}
