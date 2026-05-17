import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/attendance/views/attendance_sheet_screen.dart';
import '../../features/auth/models/user_role.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/views/login_screen.dart';
import '../../features/centers/views/centers_screen.dart';
import '../../features/classes/views/classes_screen.dart';
import '../../features/exams/views/exams_screen.dart';
import '../../features/payments/views/payments_screen.dart';
import 'app_routes.dart';

/// Builds the global [GoRouter].
///
/// Pass in the live [AuthProvider] so the router can:
///  - subscribe to auth changes via `refreshListenable`, and
///  - run role-based redirect guards in `redirect`.
class AppRouter {
  AppRouter._();

  static GoRouter build(AuthProvider auth) {
    return GoRouter(
      initialLocation: AppRoutes.login,
      refreshListenable: auth,
      debugLogDiagnostics: false,
      redirect: (context, state) => _redirect(auth, state),
      routes: _routes(),
      errorBuilder: (context, state) => _NotFoundScreen(error: state.error),
    );
  }

  // ---------------------------------------------------------------------------
  // Redirect / role guard
  // ---------------------------------------------------------------------------
  static String? _redirect(AuthProvider auth, GoRouterState state) {
    // Don't redirect mid-bootstrap - the splash screen handles loading.
    if (auth.isBootstrapping) return null;

    final loggedIn = auth.isAuthenticated;
    final goingToLogin = state.matchedLocation == AppRoutes.login;

    if (!loggedIn) {
      return goingToLogin ? null : AppRoutes.login;
    }

    // Authenticated user landing on /login -> bounce to their home.
    if (goingToLogin) return _homeFor(auth.role!);

    // Enforce role scoping: trying to enter a path outside your role's scope?
    if (!_isPathAllowed(state.matchedLocation, auth.role!)) {
      return AppRoutes.forbidden;
    }

    return null;
  }

  static String _homeFor(UserRole role) {
    switch (role) {
      case UserRole.teacherAdmin:
        return AppRoutes.adminDashboard;
      case UserRole.centerManager:
        return AppRoutes.managerHome;
      case UserRole.student:
        return AppRoutes.studentHome;
    }
  }

  static bool _isPathAllowed(String location, UserRole role) {
    if (location == AppRoutes.forbidden) return true;
    switch (role) {
      case UserRole.teacherAdmin:
        return location.startsWith('/admin');
      case UserRole.centerManager:
        return location.startsWith('/manager');
      case UserRole.student:
        return location.startsWith('/student');
    }
  }

  // ---------------------------------------------------------------------------
  // Route table
  // ---------------------------------------------------------------------------
  static List<RouteBase> _routes() {
    return [
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.forbidden,
        builder: (_, __) => const _ForbiddenScreen(),
      ),

      // --- Teacher Admin ---
      GoRoute(
        path: AppRoutes.adminDashboard,
        builder: (_, __) => const _AdminDashboardScreen(),
        routes: [
          GoRoute(path: 'centers', builder: (_, __) => const CentersScreen()),
          GoRoute(path: 'classes', builder: (_, __) => const ClassesScreen()),
          GoRoute(path: 'payments', builder: (_, __) => const PaymentsScreen()),
          GoRoute(path: 'exams', builder: (_, __) => const ExamsScreen()),
        ],
      ),

      // --- Center Manager ---
      GoRoute(
        path: AppRoutes.managerHome,
        builder: (_, __) => const _ManagerHomeScreen(),
        routes: [
          GoRoute(
            path: 'attendance',
            builder: (_, __) => const AttendanceSheetScreen(),
          ),
          GoRoute(path: 'payments', builder: (_, __) => const PaymentsScreen()),
          GoRoute(path: 'exams', builder: (_, __) => const ExamsScreen()),
        ],
      ),

      // --- Student ---
      GoRoute(
        path: AppRoutes.studentHome,
        builder: (_, __) => const _StudentHomeScreen(),
        routes: [
          GoRoute(
            path: 'attendance',
            builder: (_, __) => const AttendanceSheetScreen(readOnly: true),
          ),
          GoRoute(path: 'payments', builder: (_, __) => const PaymentsScreen()),
          GoRoute(path: 'exams', builder: (_, __) => const ExamsScreen()),
        ],
      ),
    ];
  }
}

// =============================================================================
// Lightweight default landing screens - keep the router self-contained.
// Real product screens live in their feature directories.
// =============================================================================

class _AdminDashboardScreen extends StatelessWidget {
  const _AdminDashboardScreen();
  @override
  Widget build(BuildContext context) =>
      const _PlaceholderScreen(title: 'Admin Dashboard');
}

class _ManagerHomeScreen extends StatelessWidget {
  const _ManagerHomeScreen();
  @override
  Widget build(BuildContext context) =>
      const _PlaceholderScreen(title: 'Center Manager');
}

class _StudentHomeScreen extends StatelessWidget {
  const _StudentHomeScreen();
  @override
  Widget build(BuildContext context) =>
      const _PlaceholderScreen(title: 'My Dashboard');
}

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}

class _ForbiddenScreen extends StatelessWidget {
  const _ForbiddenScreen();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Access denied')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'You do not have permission to view this page.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen({this.error});
  final Exception? error;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Not found')),
      body: Center(child: Text(error?.toString() ?? 'Page not found')),
    );
  }
}
