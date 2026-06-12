class UserSettingsModel {
  const UserSettingsModel({
    required this.userId,
    required this.language,
    required this.theme,
  });

  final String userId;
  final String language;
  final String theme;

  factory UserSettingsModel.fromJson(Map<String, dynamic> json) {
    return UserSettingsModel(
      userId: json['user_id'] as String,
      language: json['language'] as String? ?? 'es',
      theme: json['theme'] as String? ?? 'light',
    );
  }
}
