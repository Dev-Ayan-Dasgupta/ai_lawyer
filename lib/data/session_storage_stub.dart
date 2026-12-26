import 'package:shared_preferences/shared_preferences.dart';

const _sessionStorageKey = 'counselos.session.v1';

Future<String?> loadStoredSession() async {
  final preferences = await SharedPreferences.getInstance();
  return preferences.getString(_sessionStorageKey);
}

Future<void> saveStoredSession(String value) async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.setString(_sessionStorageKey, value);
}

Future<void> clearStoredSession() async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.remove(_sessionStorageKey);
}
