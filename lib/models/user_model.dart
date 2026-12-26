
class UserModel {
  final String id;
  final String email;
  final String? name;
  final List<String> roles;

  UserModel({
    required this.id,
    required this.email,
    this.name,
    this.roles = const [],
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final taxpayerProfile = json['taxpayer_profile'];
    final advisorProfile = json['advisor_profile'];

    String? fullName;

    if (taxpayerProfile is Map<String, dynamic>) {
      fullName = taxpayerProfile['full_name'] as String?;
    } else if (advisorProfile is Map<String, dynamic>) {
      fullName = advisorProfile['full_name'] as String?;
    }

    return UserModel(
      id: (json['user_id'] ?? json['id']).toString(),
      email: json['email'] as String,
      name: fullName,
      roles: json['roles'] is List
          ? List<String>.from(json['roles'])
          : json['role'] != null
              ? [json['role'].toString()]
              : [],
    );
  }
}
