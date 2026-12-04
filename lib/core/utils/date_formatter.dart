class DateFormatter {
  DateFormatter._();

  static const List<String> _monthAbbreviations = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String formatDayMonthYear(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _monthAbbreviations[date.month - 1];
    final year = date.year.toString();
    return '$day $month $year';
  }

  static String formatTime12h(DateTime date) {
    final rawHour = date.hour;
    final period = rawHour >= 12 ? 'PM' : 'AM';
    final hour12 = rawHour == 0
        ? 12
        : (rawHour > 12 ? rawHour - 12 : rawHour);
    final hour = hour12.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  static String formatDateTime(DateTime date) {
    return '${formatDayMonthYear(date)}, ${formatTime12h(date)}';
  }

  static String formatStayedDuration(Duration duration) {
    final safe = duration.isNegative ? Duration.zero : duration;
    if (safe.inMinutes < 1) {
      return '< 1m';
    }
    final hours = safe.inHours;
    final minutes = safe.inMinutes % 60;
    if (hours == 0) {
      return '${minutes}m';
    }
    if (minutes == 0) {
      return '${hours}h';
    }
    return '${hours}h ${minutes}m';
  }
}
