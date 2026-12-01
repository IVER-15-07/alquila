// lib/data/models/profile_model.dart
class ProfileModel {
  const ProfileModel({
    required this.id,
    required this.email,
    this.fullName,
    this.phone,
    this.avatarUrl,
    required this.verificationStatus,
    required this.isActive,
    this.roleIds = const [],
  });

  final String id;
  final String email;
  final String? fullName;
  final String? phone;
  final String? avatarUrl;
  final String verificationStatus;
  final bool isActive;
  final List<int> roleIds;

  bool get isAgent => roleIds.contains(3);
  bool get isExplorer => roleIds.contains(4);

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final rolesList = (json['user_roles'] as List<dynamic>?)
            ?.map((r) => (r['role_id'] as num).toInt())
            .toList() ??
        [];

    return ProfileModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      verificationStatus:
          (json['verification_status'] as String?) ?? 'pending',
      isActive: (json['is_active'] as bool?) ?? true,
      roleIds: rolesList,
    );
  }
}