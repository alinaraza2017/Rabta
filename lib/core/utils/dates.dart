import 'package:intl/intl.dart';

abstract final class Dates {
  static final _day = DateFormat('d MMM yyyy');
  static final _short = DateFormat('d MMM');
  static final _monthName = DateFormat('MMMM yyyy');
  static final _month = DateFormat('yyyy-MM');

  static String day(DateTime d) => _day.format(d);
  static String short(DateTime d) => _short.format(d);
  static String month(DateTime d) => _monthName.format(d);
  static String monthKey(DateTime d) => _month.format(d);

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Whole calendar days from [from] to [to] (DST safe).
  static int daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// "Today", "Tomorrow", "3 days ago", "in 5 days".
  static String relative(DateTime d, DateTime now) =>
      switch (daysBetween(now, d)) {
        0 => 'Today',
        1 => 'Tomorrow',
        -1 => 'Yesterday',
        < 0 && final n => '${-n} days ago',
        final n => 'in $n days',
      };

  /// Like [relative], but a past date reads as late: "Overdue by 3 days".
  static String due(DateTime d, DateTime now) => switch (daysBetween(now, d)) {
    -1 => 'Overdue by 1 day',
    < 0 && final n => 'Overdue by ${-n} days',
    _ => 'Follow up: ${relative(d, now)}',
  };
}
