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
}
