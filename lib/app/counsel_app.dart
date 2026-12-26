import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';
import '../data/api_client.dart';
import '../features/ai/presentation/ai_page.dart';
import '../features/auth/presentation/auth_page.dart';
import '../features/calendar/presentation/calendar_page.dart';
import '../features/clients/presentation/clients_page.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import '../features/matters/presentation/matter_detail_page.dart';
import '../features/matters/presentation/matters_page.dart';
import 'app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  ref.watch(sessionProvider.select((session) => session.initialized));
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final signedIn = ref.read(sessionProvider).session != null;
      if (!ref.read(sessionProvider).initialized) return null;
      final authLocation = {
        '/login',
        '/register',
        '/forgot-password',
        '/reset-password',
      }.contains(state.uri.path);
      if (!signedIn && !authLocation) return '/login';
      if (signedIn && authLocation) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, _) => const AuthPage(register: false),
      ),
      GoRoute(
        path: '/register',
        builder: (_, _) => const AuthPage(register: true),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, state) => ForgotPasswordPage(
          initialEmail: state.uri.queryParameters['email'] ?? '',
        ),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, state) =>
            ResetPasswordPage(token: state.uri.queryParameters['token'] ?? ''),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const DashboardPage()),
          GoRoute(path: '/matters', builder: (_, _) => const MattersPage()),
          GoRoute(
            path: '/matters/:matterId',
            builder: (_, state) =>
                MatterDetailPage(matterId: state.pathParameters['matterId']!),
          ),
          GoRoute(path: '/clients', builder: (_, _) => const ClientsPage()),
          GoRoute(path: '/calendar', builder: (_, _) => const CalendarPage()),
          GoRoute(path: '/ai', builder: (_, _) => const AiPage()),
        ],
      ),
    ],
  );
});

class CounselApp extends ConsumerWidget {
  const CounselApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (!session.initialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: GoogleFonts.nunito().fontFamily),
        home: const Scaffold(
          backgroundColor: canvas,
          body: Center(child: CircularProgressIndicator(color: forest)),
        ),
      );
    }
    return MaterialApp.router(
      title: 'CounselOS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: forest,
          surface: Colors.white,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: forest,
            foregroundColor: Colors.white,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: forest,
            foregroundColor: Colors.white,
          ),
        ),
        fontFamily: GoogleFonts.nunito().fontFamily,
        textTheme: GoogleFonts.nunitoTextTheme().copyWith(
          headlineSmall: TextStyle(
            color: ink,
            fontSize: 25,
            fontWeight: FontWeight.w700,
            letterSpacing: -.6,
          ),
          titleLarge: TextStyle(
            color: ink,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: TextStyle(
            color: ink,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          bodyMedium: TextStyle(color: Color(0xFF53625A), fontSize: 13),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE6EAE5)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE6EAE5)),
          ),
        ),
      ),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
