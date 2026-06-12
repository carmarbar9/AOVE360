class UserPreferencesModel {
  const UserPreferencesModel({required this.language, required this.theme});

  final String language;
  final String theme;

  bool get isSpanish => language != 'en';
}
