import 'dart:convert';

import 'user_role.dart';

/// The currently authenticated principal.
///
/// For a Center Manager [assignedCenterIds] enumerates the centers they may
/// view/edit. For a Student [studentId] is their own profile id.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.assignedCenterIds = const [],
    this.studentId,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final List<String> assignedCenterIds;
  final String? studentId;
  final String? avatarUrl;

  bool canAccessCenter(String centerId) {
    if (role.isAdmin) return true;
    if (role.isManager) return assignedCenterIds.contains(centerId);
    return false;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role.wire,
        'assignedCenterIds': assignedCenterIds,
        'studentId': studentId,
        'avatarUrl': avatarUrl,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'] as String,
        name: (json['name'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        role: UserRole.fromWire(json['role'] as String?),
        assignedCenterIds: ((json['assignedCenterIds'] as List?) ?? const [])
            .cast<String>(),
        studentId: json['studentId'] as String?,
        avatarUrl: json['avatarUrl'] as String?,
      );

  String encode() => jsonEncode(toJson());

  factory AuthUser.decode(String raw) =>
      AuthUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}
