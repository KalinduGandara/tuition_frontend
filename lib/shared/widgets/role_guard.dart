import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/models/user_role.dart';
import '../../features/auth/providers/auth_provider.dart';

/// How the guard should treat an unauthorized user.
enum RoleGuardMode {
  /// Render nothing (returns [fallback] or [SizedBox.shrink]).
  hide,

  /// Show the child but wrapped in an [AbsorbPointer] + reduced opacity so
  /// the user can see the affordance but cannot interact with it.
  disable,
}

/// Declarative role-based UI gate.
///
/// Example:
/// ```dart
/// RoleGuard(
///   allow: const {UserRole.teacherAdmin},
///   mode: RoleGuardMode.hide,
///   child: IconButton(
///     icon: const Icon(Icons.delete_outline),
///     onPressed: _deleteTransaction,
///   ),
/// )
/// ```
class RoleGuard extends StatelessWidget {
  const RoleGuard({
    super.key,
    required this.allow,
    required this.child,
    this.mode = RoleGuardMode.hide,
    this.fallback,
  });

  /// Roles that are permitted to interact with [child].
  final Set<UserRole> allow;

  /// Behavior for users NOT in [allow].
  final RoleGuardMode mode;

  /// Optional widget to show instead of nothing when [mode] is [hide].
  final Widget? fallback;

  final Widget child;

  /// Convenience: shorthand for `allow: {UserRole.teacherAdmin}`.
  factory RoleGuard.adminOnly({
    Key? key,
    required Widget child,
    RoleGuardMode mode = RoleGuardMode.hide,
    Widget? fallback,
  }) {
    return RoleGuard(
      key: key,
      allow: const {UserRole.teacherAdmin},
      mode: mode,
      fallback: fallback,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    // `select` keeps rebuilds cheap - only re-renders when role changes.
    final UserRole? role = context.select<AuthProvider, UserRole?>(
      (a) => a.role,
    );

    final bool permitted = role != null && allow.contains(role);
    if (permitted) return child;

    switch (mode) {
      case RoleGuardMode.hide:
        return fallback ?? const SizedBox.shrink();
      case RoleGuardMode.disable:
        return ExcludeSemantics(
          child: Opacity(
            opacity: 0.45,
            child: AbsorbPointer(child: child),
          ),
        );
    }
  }
}

/// Imperative variant for use inside `if (...)` branches in build methods.
bool currentUserHasRole(BuildContext context, Set<UserRole> allow) {
  final role = context.read<AuthProvider>().role;
  return role != null && allow.contains(role);
}
