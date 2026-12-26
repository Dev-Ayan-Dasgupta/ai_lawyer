import 'session_storage_stub.dart'
    if (dart.library.html) 'session_storage_web.dart'
    as platform;

Future<String?> loadStoredSession() => platform.loadStoredSession();

Future<void> saveStoredSession(String value) =>
    platform.saveStoredSession(value);

Future<void> clearStoredSession() => platform.clearStoredSession();
