class LocalizedText {
  const LocalizedText._();

  static String choose({
    required String spanish,
    String? english,
    required bool isEnglish,
  }) {
    if (isEnglish) {
      final value = english?.trim();
      if (value != null && value.isNotEmpty) return value;
    }

    return spanish;
  }

  static List<String> chooseList({
    required List<String> spanish,
    List<String> english = const [],
    required bool isEnglish,
  }) {
    if (isEnglish) {
      final values = english
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList(growable: false);
      if (values.isNotEmpty) return values;
    }

    return spanish;
  }
}
