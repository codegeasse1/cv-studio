import '../models/resume_models.dart';

class DateFormatter {
  static const List<String> _shortMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const List<String> _fullMonths = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static String format(String raw, ResumeDateFormat style) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.toLowerCase() == 'present' || trimmed.toLowerCase() == 'current') {
      return 'Present';
    }

    // Parse YYYY-MM or MM/YYYY or YYYY
    final isoMatch = RegExp(r'^(\d{4})[-/](\d{1,2})$').firstMatch(trimmed);
    final slashMatch = RegExp(r'^(\d{1,2})[-/](\d{4})$').firstMatch(trimmed);
    final yearMatch = RegExp(r'^(\d{4})$').firstMatch(trimmed);

    int? year;
    int? month;

    if (isoMatch != null) {
      year = int.tryParse(isoMatch.group(1)!);
      month = int.tryParse(isoMatch.group(2)!);
    } else if (slashMatch != null) {
      month = int.tryParse(slashMatch.group(1)!);
      year = int.tryParse(slashMatch.group(2)!);
    } else if (yearMatch != null) {
      year = int.tryParse(yearMatch.group(1)!);
    }

    if (year == null) return trimmed;
    if (month == null || month < 1 || month > 12) return '$year';

    switch (style) {
      case ResumeDateFormat.shortMonthYear:
        return '${_shortMonths[month - 1]} $year';
      case ResumeDateFormat.numericSlash:
        return '${month.toString().padLeft(2, '0')}/$year';
      case ResumeDateFormat.fullMonthYear:
        return '${_fullMonths[month - 1]} $year';
      case ResumeDateFormat.yearOnly:
        return '$year';
    }
  }

  static String formatRange(
    String start,
    String end,
    ResumeDateFormat style, {
    bool isCurrent = false,
  }) {
    final s = format(start, style);
    final e = isCurrent ? 'Present' : format(end, style);
    if (s.isEmpty && e.isEmpty) return '';
    if (s.isEmpty) return e;
    if (e.isEmpty) return s;
    return '$s – $e';
  }
}
