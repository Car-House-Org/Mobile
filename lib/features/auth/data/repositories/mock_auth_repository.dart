import 'package:car_house_app/core/models/ticket_status.dart';
import 'package:car_house_app/features/auth/data/models/user_model.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class MockAuthRepository {
  MockAuthRepository._() {
    _seedDefaultUsers();
  }

  static final MockAuthRepository instance = MockAuthRepository._();

  final List<UserModel> _users = [];
  UserModel? _currentUser;
  int _nextId = 2;

  UserModel? get currentUser => _currentUser;

  void _seedDefaultUsers() {
    _users
      ..clear()
      ..add(
        UserModel(
          id: 'user_1',
          firstName: 'Hisham',
          lastName: 'Nasser',
          email: 'hisham@gmail.com',
          password: '123456789',
          phoneNumber: '+201012345678',
          dateOfBirth: DateTime(2005, 9, 1),
          ticketStatus: TicketStatus.none,
        ),
      );
    _currentUser = null;
    _nextId = 2;
  }

  void resetForTesting() {
    _seedDefaultUsers();
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final normalizedEmail = email.trim().toLowerCase();
    for (final user in _users) {
      if (user.email.toLowerCase() == normalizedEmail &&
          user.password == password) {
        _currentUser = user;
        return user;
      }
    }

    throw const AuthException('Invalid email or password');
  }

  Future<UserModel> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final normalizedEmail = email.trim().toLowerCase();
    final emailExists = _users.any(
      (user) => user.email.toLowerCase() == normalizedEmail,
    );
    if (emailExists) {
      throw const AuthException('An account with this email already exists');
    }

    final newUser = UserModel(
      id: 'user_${_nextId++}',
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: email.trim(),
      password: password,
    );

    _users.add(newUser);
    _currentUser = newUser;
    return newUser;
  }

  Future<UserModel> completeProfile({
    required String phoneNumber,
    required DateTime dateOfBirth,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final activeUser = _currentUser;
    if (activeUser == null) {
      throw const AuthException('No active user session');
    }

    final updatedUser = activeUser.copyWith(
      phoneNumber: phoneNumber,
      dateOfBirth: dateOfBirth,
    );

    final index = _users.indexWhere((u) => u.id == activeUser.id);
    if (index != -1) {
      _users[index] = updatedUser;
    }
    _currentUser = updatedUser;
    return updatedUser;
  }

  Future<UserModel> updateProfile({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required DateTime dateOfBirth,
    String? avatarPath,
    bool clearAvatar = false,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final activeUser = _currentUser;
    if (activeUser == null) {
      throw const AuthException('No active user session');
    }

    final updatedUser = activeUser.copyWith(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      phoneNumber: phoneNumber,
      dateOfBirth: dateOfBirth,
      avatarPath: avatarPath,
      clearAvatar: clearAvatar,
    );

    final index = _users.indexWhere((u) => u.id == activeUser.id);
    if (index != -1) {
      _users[index] = updatedUser;
    }
    _currentUser = updatedUser;
    return updatedUser;
  }

  UserModel? updateTicketStatus(String userId, TicketStatus status) {
    final index = _users.indexWhere((u) => u.id == userId);
    if (index == -1) {
      return null;
    }
    final updated = _users[index].copyWith(ticketStatus: status);
    _users[index] = updated;
    if (_currentUser?.id == userId) {
      _currentUser = updated;
    }
    return updated;
  }

  Future<void> logout() async {
    _currentUser = null;
  }
}
