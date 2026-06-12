class ExperienceDateTime {
  const ExperienceDateTime._();

  static String toStorageValue(DateTime dateTime) {
    final local = dateTime.toLocal();
    return '${_fourDigits(local.year)}-${_twoDigits(local.month)}-'
        '${_twoDigits(local.day)}T${_twoDigits(local.hour)}:'
        '${_twoDigits(local.minute)}:${_twoDigits(local.second)}';
  }

  static DateTime? parse(Object? value) {
    if (value is! String || value.trim().isEmpty) return null;

    final match = RegExp(
      r'^(\d{4})-(\d{2})-(\d{2})[T\s](\d{2}):(\d{2})(?::(\d{2}))?',
    ).firstMatch(value.trim());
    if (match == null) return DateTime.tryParse(value);

    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final hour = int.parse(match.group(4)!);
    final minute = int.parse(match.group(5)!);
    final second = int.tryParse(match.group(6) ?? '0') ?? 0;

    return DateTime(year, month, day, hour, minute, second);
  }

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');

  static String _fourDigits(int value) => value.toString().padLeft(4, '0');
}
