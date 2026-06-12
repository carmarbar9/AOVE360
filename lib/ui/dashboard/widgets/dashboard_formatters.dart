String formatDashboardDate(DateTime date) {
  final localDate = date.toLocal();
  final day = localDate.day.toString().padLeft(2, '0');
  final month = localDate.month.toString().padLeft(2, '0');
  return '$day/$month/${localDate.year}';
}

String formatDashboardDateTime(DateTime date) {
  final localDate = date.toLocal();
  return '${formatDashboardDate(localDate)} ${formatDashboardTime(localDate)}';
}

String formatDashboardTime(DateTime date) {
  final localDate = date.toLocal();
  final hour = localDate.hour.toString().padLeft(2, '0');
  final minute = localDate.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

String formatDashboardPrice(double price) {
  return '${price.toStringAsFixed(2)} EUR';
}
