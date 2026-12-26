import 'dart:convert';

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
    final decodedLegacy = jsonDecode(legacy);
    final sessionJson = decodedLegacy is String ? decodedLegacy : legacy;
    storage.setItem(_sessionStorageKey, sessionJson);
    storage.removeItem(_legacyStorageKey);
    return sessionJson;
  }
  return null;
}

Future<void> saveStoredSession(String value) async {
  web.window.localStorage.setItem(_sessionStorageKey, value);
}

Future<void> clearStoredSession() async {
  web.window.localStorage.removeItem(_sessionStorageKey);
  web.window.localStorage.removeItem(_legacyStorageKey);
}
