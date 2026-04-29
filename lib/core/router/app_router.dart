import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:unirate/features/auth/domain/repositories/auth_repository.dart';
import 'package:unirate/features/auth/presentation/screens/login_screen.dart';
import 'package:unirate/features/auth/presentation/screens/register_screen.dart';
import 'package:unirate/features/map/presentation/screens/map_screen.dart';
import 'package:unirate/features/profile/presentation/screens/profile_screen.dart';
import 'package:unirate/features/rate/presentation/screens/rate_screen.dart';
import 'package:unirate/features/reviews/presentation/screens/review_screen.dart';
import 'package:unirate/features/teachers/presentation/screens/teacher_detail_screen.dart';
import 'package:unirate/features/teachers/presentation/screens/teachers_screen.dart';
import 'package:unirate/features/universities/presentation/screens/universities_screen.dart';
import 'package:unirate/shared/screens/home_shell.dart';
import 'package:unirate/shared/screens/not_found_screen.dart';

abstract final class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/';
  static const String map = '/map';
  static const String rate = '/rate';
  static const String profile = '/profile';
  static const String teachers = '/teachers';
  static const String teacherDetail = '/teachers/:id';
  static const String addReview = '/teachers/:id/review';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateChangesProvider);

  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      if (!isLoggedIn && !isAuthRoute) return AppRoutes.login;
      if (isLoggedIn && isAuthRoute) return AppRoutes.home;
      return null;
    },
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      // ── Auth ───────────────────────────────────────────────────────────────
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: AppRoutes.register, builder: (_, __) => const RegisterScreen()),

      // ── Main shell with bottom nav ─────────────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => HomeShell(child: child),
        routes: [
          GoRoute(path: AppRoutes.home, builder: (_, __) => const HomeScreen()),
          GoRoute(path: AppRoutes.map, builder: (_, __) => const MapScreen()),
          GoRoute(path: AppRoutes.rate, builder: (_, __) => const RateScreen()),
          GoRoute(path: AppRoutes.profile, builder: (_, __) => const ProfileScreen()),
          GoRoute(
            path: AppRoutes.teachers,
            builder: (_, __) => const TeachersScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) => TeacherDetailScreen(
                  teacherId: state.pathParameters['id']!,
                ),
                routes: [
                  GoRoute(
                    path: 'review',
                    builder: (_, state) => ReviewScreen(
                      teacherId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
