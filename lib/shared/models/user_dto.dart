import 'json_helpers.dart';

/// Kullanıcı DTO modeli.
/// Hem login/register yanıtındaki dar yapıyı hem de `/auth/me` yanıtındaki
/// genişletilmiş alanları destekler.
class UserDto {
  const UserDto({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.department,
    this.studentNumber,
    this.avatarUrl,
    this.createdAt,
  });

  final String id;
  final String email;
  final String fullName;

  /// Backend enum değerleri doğrulanmadığı için String olarak tutulur.
  final String role;
  final String? department;
  final String? studentNumber;
  final String? avatarUrl;
  final DateTime? createdAt;

  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: JsonHelpers.parseRequiredString(json, 'id', context: 'UserDto'),
      email: JsonHelpers.parseRequiredString(json, 'email', context: 'UserDto'),
      fullName:
          JsonHelpers.parseRequiredString(json, 'fullName', context: 'UserDto'),
      role: JsonHelpers.parseRequiredString(json, 'role', context: 'UserDto'),
      department: json['department'] as String?,
      studentNumber: json['studentNumber'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      createdAt: JsonHelpers.parseDateTimeNullable(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      'role': role,
      if (department != null) 'department': department,
      if (studentNumber != null) 'studentNumber': studentNumber,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }
}
