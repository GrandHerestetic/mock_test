import 'package:flutter_app/state/auth_service.dart';

/// In-memory guest auth for tests. First [ensureSignedIn] is a new user;
/// later calls with the same instance are returning visits.
class FakeAuthService implements AuthService {
  FakeAuthService({this.existingUid});

  /// If set, the user is already signed in (not first auth).
  final String? existingUid;

  String? _uid;

  @override
  Future<AuthSession> ensureSignedIn() {
    if (_uid != null) {
      return Future<AuthSession>.value(
        AuthSession(uid: _uid!, isFirstAuth: false),
      );
    }
    if (existingUid != null) {
      _uid = existingUid;
      return Future<AuthSession>.value(
        AuthSession(uid: _uid!, isFirstAuth: false),
      );
    }
    _uid = 'fake-uid';
    return Future<AuthSession>.value(
      const AuthSession(uid: 'fake-uid', isFirstAuth: true),
    );
  }
}
