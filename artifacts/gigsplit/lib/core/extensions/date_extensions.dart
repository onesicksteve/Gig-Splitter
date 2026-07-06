import 'package:intl/intl.dart';

extension DateTimeExtensions on DateTime {
  /// e.g. "Mon 14 Jul"
  String get shortDate => DateFormat('EEE d MMM').format(this);

  /// e.g. "14 July 2025"
  String get longDate => DateFormat('d MMMM y').format(this);

  /// e.g. "14 Jul 2025"
  String get medDate => DateFormat('d MMM y').format(this);

  /// e.g. "21:30"
  String get timeHm => DateFormat('HH:mm').format(this);

  /// e.g. "9:30 PM"
  String get time12 => DateFormat('h:mm a').format(this);

  /// e.g. "July 2025"
  String get monthYear => DateFormat('MMMM y').format(this);

  /// e.g. "2025-07-14"
  String get isoDate => DateFormat('y-MM-dd').format(this);

  /// True if same calendar day as [other].
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// True if this date is in the same month/year as [other].
  bool isSameMonth(DateTime other) =>
      year == other.year && month == other.month;

  /// Returns start of day.
  DateTime get startOfDay => DateTime(year, month, day);

  /// Returns end of day.
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59);

  /// "Today", "Tomorrow", "Yesterday", or short date.
  String get relativeLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final self = DateTime(year, month, day);
    final diff = self.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    return shortDate;
  }
}
