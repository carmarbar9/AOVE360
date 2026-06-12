class ProfileModel {
  final String id;
  final String email;
  final String role;
  final DateTime createdAt;

  ProfileModel({
    required this.id,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
