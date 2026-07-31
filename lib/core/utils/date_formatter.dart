import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _dayMonthYear = DateFormat('dd/MM/yyyy');
  static final DateFormat _dayMonthYearTime = DateFormat('dd/MM/yyyy hh:mm a');
  static final DateFormat _monthYear = DateFormat('MMM yyyy');
  static final DateFormat _dayName = DateFormat('EEEE');
  static final DateFormat _iso = DateFormat('yyyy-MM-dd');

  static String dayMonthYear(DateTime date) => _dayMonthYear.format(date);
  static String dayMonthYearTime(DateTime date) => _dayMonthYearTime.format(date);
  static String monthYear(DateTime date) => _monthYear.format(date);
  static String dayName(DateTime date) => _dayName.format(date);
  static String iso(DateTime date) => _iso.format(date);

  static String relative(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    if (diff.inDays < 30) return '${diff.inDays ~/ 7} weeks ago';
    return dayMonthYear(date);
  }

  static String dueStatus(DateTime? dueDate) {
    if (dueDate == null) return '';
    final now = DateTime.now();
    final diff = dueDate.difference(now).inDays;

    if (diff < 0) return 'Overdue by ${diff.abs()} days';
    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    return 'Due in $diff days';
  }
}
