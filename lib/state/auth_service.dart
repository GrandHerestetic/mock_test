import 'package:shared_preferences/shared_preferences.dart';

class AuthSession {
  const AuthSession({required this.uid, required this.isFirstAuth});

  final String uid;

  /// True the first time this device has no local login flag.
  final bool isFirstAuth;
}

abstract class AuthService {
  Future<AuthSession> ensureSignedIn();
}

/// Guest identity stored on-device. Survives app restarts, not reinstalls.
class LocalAuthService implements AuthService {
  LocalAuthService({SharedPreferences? prefs}) : _prefs = prefs;

  static const loggedInKey = 'has_logged_in_before';
  static const uidKey = 'local_uid';
  static const defaultUid = 'local-user';

  SharedPreferences? _prefs;

  @override
  Future<AuthSession> ensureSignedIn() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    final hasLoggedIn = prefs.getBool(loggedInKey) ?? false;
    if (hasLoggedIn) {
      return AuthSession(
        uid: prefs.getString(uidKey) ?? defaultUid,
        isFirstAuth: false,
      );
    }

    await prefs.setString(uidKey, defaultUid);
    await prefs.setBool(loggedInKey, true);
    return const AuthSession(uid: defaultUid, isFirstAuth: true);
  }
}
