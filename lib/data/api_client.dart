import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session_storage.dart';

class AuthSession {
  const AuthSession({
    required this.token,
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    required this.firmId,
    required this.firmName,
  });

  final String token;
  final String userId;
  final String name;
  final String email;
  final String role;
  final String firmId;
  final String firmName;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    final firm = json['firm'] as Map<String, dynamic>;
    return AuthSession(
      token: json['access_token'] as String,
      userId: user['id'] as String,
      name: user['full_name'] as String,
      email: user['email'] as String,
      role: user['role'] as String,
      firmId: firm['id'] as String,
      firmName: firm['name'] as String,
    );
  }

  Map<String, dynamic> toStoredJson() => {
    'token': token,
    'user_id': userId,
    'name': name,
    'email': email,
    'role': role,
    'firm_id': firmId,
    'firm_name': firmName,
  };

  factory AuthSession.fromStoredJson(Map<String, dynamic> json) => AuthSession(
    token: json['token'] as String,
    userId: json['user_id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    role: json['role'] as String,
    firmId: json['firm_id'] as String,
    firmName: json['firm_name'] as String,
  );
}

class ClientRecord {
  const ClientRecord({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.notes,
  });

  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? notes;

  factory ClientRecord.fromJson(Map<String, dynamic> json) => ClientRecord(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String?,
    phone: json['phone'] as String?,
    notes: json['notes'] as String?,
  );
}

class MatterRecord {
  const MatterRecord({
    required this.id,
    required this.clientId,
    required this.title,
    required this.status,
    this.court,
    this.caseNumber,
    this.matterType,
  });

  final String id;
  final String clientId;
  final String title;
  final String status;
  final String? court;
  final String? caseNumber;
  final String? matterType;

  factory MatterRecord.fromJson(Map<String, dynamic> json) => MatterRecord(
    id: json['id'] as String,
    clientId: json['client_id'] as String,
    title: json['title'] as String,
    status: json['status'] as String,
    court: json['court'] as String?,
    caseNumber: json['case_number'] as String?,
    matterType: json['matter_type'] as String?,
  );
}

class MatterDetail extends MatterRecord {
  const MatterDetail({
    required super.id,
    required super.clientId,
    required super.title,
    required super.status,
    required this.client,
    super.court,
    super.caseNumber,
    super.matterType,
  });

  final ClientRecord client;

  factory MatterDetail.fromJson(Map<String, dynamic> json) => MatterDetail(
    id: json['id'] as String,
    clientId: json['client_id'] as String,
    title: json['title'] as String,
    status: json['status'] as String,
    court: json['court'] as String?,
    caseNumber: json['case_number'] as String?,
    matterType: json['matter_type'] as String?,
    client: ClientRecord.fromJson(json['client'] as Map<String, dynamic>),
  );
}

class MatterStoryRecord {
  const MatterStoryRecord({
    required this.id,
    required this.matterId,
    required this.kind,
    required this.title,
    required this.billable,
    required this.createdAt,
    this.createdBy,
    this.body,
    this.hearingType,
    this.court,
    this.eventAt,
  });

  final String id;
  final String matterId;
  final String kind;
  final String title;
  final String? body;
  final String? hearingType;
  final String? court;
  final bool billable;
  final DateTime createdAt;
  final DateTime? eventAt;
  final String? createdBy;

  factory MatterStoryRecord.fromJson(Map<String, dynamic> json) =>
      MatterStoryRecord(
        id: json['id'] as String,
        matterId: json['matter_id'] as String,
        createdBy: json['created_by'] as String?,
        kind: json['kind'] as String,
        title: json['title'] as String,
        body: json['body'] as String?,
        hearingType: json['hearing_type'] as String?,
        court: json['court'] as String?,
        billable: json['billable'] as bool? ?? false,
        eventAt: DateTime.tryParse(json['event_at'] as String? ?? ''),
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      );
}

class MatterContactRecord {
  const MatterContactRecord({
    required this.id,
    required this.matterId,
    required this.kind,
    required this.name,
    this.counsel,
    this.phone,
    this.email,
    this.address,
    this.notes,
    this.court,
    this.courtRoom,
  });

  final String id;
  final String matterId;
  final String kind;
  final String name;
  final String? counsel;
  final String? phone;
  final String? email;
  final String? address;
  final String? notes;
  final String? court;
  final String? courtRoom;

  factory MatterContactRecord.fromJson(Map<String, dynamic> json) =>
      MatterContactRecord(
        id: json['id'] as String,
        matterId: json['matter_id'] as String,
        kind: json['kind'] as String,
        name: json['name'] as String,
        counsel: json['counsel'] as String?,
        phone: json['phone'] as String?,
        email: json['email'] as String?,
        address: json['address'] as String?,
        notes: json['notes'] as String?,
        court: json['court'] as String?,
        courtRoom: json['court_room'] as String?,
      );
}

class ApiClient {
  ApiClient({Dio? dio})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: const String.fromEnvironment(
                'API_BASE_URL',
                defaultValue: 'http://localhost:8000/api/v1',
              ),
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 20),
              headers: const {'Accept': 'application/json'},
            ),
          ) {
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = accessToken;
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
      ),
    );
  }

  final Dio dio;
  String? accessToken;

  Future<AuthSession> login(String email, String password) async {
    final response = await dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email.trim(), 'password': password},
    );
    return AuthSession.fromJson(response.data!);
  }

  Future<void> requestPasswordReset(String email) async {
    await dio.post<Map<String, dynamic>>(
      '/auth/forgot-password',
      data: {'email': email.trim()},
    );
  }

  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    await dio.post<Map<String, dynamic>>(
      '/auth/reset-password',
      data: {'token': token, 'new_password': password},
    );
  }

  Future<AuthSession> register({
    required String firmName,
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'firm_name': firmName.trim(),
        'full_name': name.trim(),
        'email': email.trim(),
        'password': password,
      },
    );
    return AuthSession.fromJson(response.data!);
  }

  Future<AuthSession> getCurrentSession() async {
    final response = await dio.get<Map<String, dynamic>>('/auth/me');
    return AuthSession.fromJson(response.data!);
  }

  Future<List<ClientRecord>> getClients() async {
    final response = await dio.get<List<dynamic>>('/clients');
    return response.data!
        .map((row) => ClientRecord.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<ClientRecord> createClient({
    required String name,
    String? email,
    String? phone,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      '/clients',
      data: {
        'name': name.trim(),
        if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
      },
    );
    return ClientRecord.fromJson(response.data!);
  }

  Future<List<MatterRecord>> getMatters() async {
    final response = await dio.get<List<dynamic>>('/matters');
    return response.data!
        .map((row) => MatterRecord.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<MatterDetail> getMatter(String matterId) async {
    final response = await dio.get<Map<String, dynamic>>('/matters/$matterId');
    return MatterDetail.fromJson(response.data!);
  }

  Future<List<MatterStoryRecord>> getMatterStory(String matterId) async {
    final response = await dio.get<List<dynamic>>('/matters/$matterId/story');
    return response.data!
        .map((row) => MatterStoryRecord.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<List<MatterContactRecord>> getMatterContacts(String matterId) async {
    final response = await dio.get<List<dynamic>>(
      '/matters/$matterId/contacts',
    );
    return response.data!
        .map((row) => MatterContactRecord.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<MatterContactRecord> updateMatterContact({
    required String matterId,
    required String kind,
    required String name,
    String? counsel,
    String? phone,
    String? email,
    String? address,
    String? notes,
    String? court,
    String? courtRoom,
  }) async {
    final response = await dio.put<Map<String, dynamic>>(
      '/matters/$matterId/contacts/$kind',
      data: {
        'name': name.trim(),
        'counsel': counsel?.trim(),
        'phone': phone?.trim(),
        'email': email?.trim(),
        'address': address?.trim(),
        'notes': notes?.trim(),
        'court': court?.trim(),
        'court_room': courtRoom?.trim(),
      },
    );
    return MatterContactRecord.fromJson(response.data!);
  }

  Future<MatterStoryRecord> createMatterStory({
    required String matterId,
    required String kind,
    required String title,
    String? body,
    String? hearingType,
    String? court,
    bool billable = false,
    DateTime? eventAt,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      '/matters/$matterId/story',
      data: {
        'kind': kind,
        'title': title.trim(),
        if (body != null) 'body': body.trim(),
        'hearing_type': hearingType,
        'court': court?.trim(),
        'billable': billable,
        if (eventAt != null) 'event_at': eventAt.toUtc().toIso8601String(),
      },
    );
    return MatterStoryRecord.fromJson(response.data!);
  }

  Future<MatterRecord> createMatter({
    required String clientId,
    required String title,
    String? court,
    String? caseNumber,
    String? matterType,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      '/matters',
      data: {
        'client_id': clientId,
        'title': title.trim(),
        if (court != null && court.trim().isNotEmpty) 'court': court.trim(),
        if (caseNumber != null && caseNumber.trim().isNotEmpty)
          'case_number': caseNumber.trim(),
        if (matterType != null && matterType.trim().isNotEmpty)
          'matter_type': matterType.trim(),
      },
    );
    return MatterRecord.fromJson(response.data!);
  }

  void close() => dio.close(force: true);
}

class SessionState {
  const SessionState({
    this.session,
    this.busy = false,
    this.error,
    this.initialized = false,
  });
  final AuthSession? session;
  final bool busy;
  final String? error;
  final bool initialized;

  SessionState copyWith({AuthSession? session, bool? busy, String? error}) =>
      SessionState(
        session: session ?? this.session,
        busy: busy ?? this.busy,
        error: error,
      );
}

class SessionController extends StateNotifier<SessionState> {
  SessionController(this.api) : super(const SessionState(busy: true)) {
    _restoreSession();
  }
  final ApiClient api;

  Future<void> _restoreSession() async {
    try {
      final rawSession = await loadStoredSession();
      if (rawSession == null) {
        state = const SessionState(initialized: true);
        return;
      }
      final cachedSession = AuthSession.fromStoredJson(
        jsonDecode(rawSession) as Map<String, dynamic>,
      );
      api.accessToken = cachedSession.token;
      try {
        final session = await api.getCurrentSession();
        api.accessToken = session.token;
        await _saveSession(session);
        state = SessionState(session: session, initialized: true);
      } on DioException catch (error) {
        if (error.response?.statusCode == 401) {
          api.accessToken = null;
          await clearStoredSession();
          state = const SessionState(initialized: true);
        } else {
          state = SessionState(session: cachedSession, initialized: true);
        }
      } catch (_) {
        state = SessionState(session: cachedSession, initialized: true);
      }
    } catch (_) {
      state = const SessionState(initialized: true);
    }
  }

  Future<void> _saveSession(AuthSession session) async {
    try {
      await saveStoredSession(jsonEncode(session.toStoredJson()));
    } catch (_) {
      // A browser storage failure must not turn a valid API login into a failure.
    }
  }

  Future<bool> login(String email, String password) async {
    state = const SessionState(busy: true, initialized: true);
    try {
      final session = await api.login(email, password);
      api.accessToken = session.token;
      await _saveSession(session);
      state = SessionState(session: session, initialized: true);
      return true;
    } catch (error) {
      state = SessionState(error: apiErrorMessage(error), initialized: true);
      return false;
    }
  }

  Future<bool> register({
    required String firmName,
    required String name,
    required String email,
    required String password,
  }) async {
    state = const SessionState(busy: true, initialized: true);
    try {
      final session = await api.register(
        firmName: firmName,
        name: name,
        email: email,
        password: password,
      );
      api.accessToken = session.token;
      await _saveSession(session);
      state = SessionState(session: session, initialized: true);
      return true;
    } catch (error) {
      state = SessionState(error: apiErrorMessage(error), initialized: true);
      return false;
    }
  }

  Future<void> signOut() async {
    api.accessToken = null;
    state = const SessionState(initialized: true);
    await clearStoredSession();
  }
}

String apiErrorMessage(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['detail'] != null) return data['detail'].toString();
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Could not reach the API. Check that the backend is running on port 8000.';
    }
  }
  return 'Something went wrong. Please try again.';
}

final apiClientProvider = Provider<ApiClient>((ref) {
  final api = ApiClient();
  ref.onDispose(api.close);
  return api;
});

final sessionProvider = StateNotifierProvider<SessionController, SessionState>(
  (ref) => SessionController(ref.watch(apiClientProvider)),
);

final clientsProvider = FutureProvider.autoDispose<List<ClientRecord>>(
  (ref) => ref.watch(apiClientProvider).getClients(),
);

final mattersProvider = FutureProvider.autoDispose<List<MatterRecord>>(
  (ref) => ref.watch(apiClientProvider).getMatters(),
);

final matterDetailProvider = FutureProvider.autoDispose
    .family<MatterDetail, String>(
      (ref, matterId) => ref.watch(apiClientProvider).getMatter(matterId),
    );

final matterStoryProvider = FutureProvider.autoDispose
    .family<List<MatterStoryRecord>, String>(
      (ref, matterId) => ref.watch(apiClientProvider).getMatterStory(matterId),
    );

final matterContactsProvider = FutureProvider.autoDispose
    .family<List<MatterContactRecord>, String>(
      (ref, matterId) =>
          ref.watch(apiClientProvider).getMatterContacts(matterId),
    );
