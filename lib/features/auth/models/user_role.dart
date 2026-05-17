/// Canonical role enumeration used app-wide for access control.
///
/// The string value is what the backend serializes in the JWT payload,
/// so do NOT rename without coordinating a contract change.
enum UserRole {
  teacherAdmin('TEACHER_ADMIN'),
  centerManager('CENTER_MANAGER'),
  student('STUDENT');

  const UserRole(this.wire);

  /// The exact string used over the wire / in the JWT.
  final String wire;

  static UserRole fromWire(String? value) {
    return UserRole.values.firstWhere(
      (r) => r.wire == value,
      orElse: () => UserRole.student,
    );
  }

  bool get isAdmin => this == UserRole.teacherAdmin;
  bool get isManager => this == UserRole.centerManager;
  bool get isStudent => this == UserRole.student;
}
