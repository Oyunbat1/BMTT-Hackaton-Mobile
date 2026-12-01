enum UserRole { student, school, beg, ministry }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
        UserRole.student => 'Сурагч',
        UserRole.school => 'Сургуулийн удирдлага',
        UserRole.beg => 'Боловсролын газар',
        UserRole.ministry => 'Яам',
      };
}

class AppUser {
  const AppUser({
    required this.id,
    required this.role,
    required this.name,
    this.schoolId,
    this.begId,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as int,
        role: UserRole.values.byName(json['role'] as String),
        name: json['name'] as String? ?? '',
        schoolId: json['schoolId'] as int?,
        begId: json['begId'] as int?,
      );

  final int id;
  final UserRole role;
  final String name;
  final int? schoolId;
  final int? begId;

  bool get isStudent => role == UserRole.student;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'role': role.name,
        'name': name,
        'schoolId': schoolId,
        'begId': begId,
      };
}
