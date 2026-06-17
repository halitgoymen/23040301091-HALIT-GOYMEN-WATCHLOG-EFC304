import '../models/user_model.dart';

class SessionManager {
  static final SessionManager instance = SessionManager._init();
  SessionManager._init();

  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  int get userId => _currentUser?.id ?? 0;
  bool get isLoggedIn => _currentUser != null;

  void setUser(UserModel user) {
    _currentUser = user;
  }

  void clearUser() {
    _currentUser = null;
  }
}
