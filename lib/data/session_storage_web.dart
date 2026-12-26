import 'package:web/web.dart' as web;

const _sessionStorageKey = 'counselos.session.v1';
const _legacyStorageKey = 'flutter.counselos.session.v1';

Future<String?> loadStoredSession() async {
  final storage = web.window.localStorage;
  final current = storage.getItem(_sessionStorageKey);
  if (current != null) return current;

  // Migrate sessions written by the previous SharedPreferences web adapter.
  final legacy = storage.getItem(_legacyStorageKey);
  if (legacy != null) {
    storage.setItem(_sessionStorageKey, legacy);
    storage.removeItem(_legacyStorageKey);
  }
  return legacy;
}

Future<void> saveStoredSession(String value) async {
  web.window.localStorage.setItem(_sessionStorageKey, value);
}

Future<void> clearStoredSession() async {
  web.window.localStorage.removeItem(_sessionStorageKey);
  web.window.localStorage.removeItem(_legacyStorageKey);
}
