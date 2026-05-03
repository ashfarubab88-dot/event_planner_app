import 'package:intl/intl.dart';

class DateFormatter {
  /// Format date to 'dd MMM yyyy'
  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  /// Format date to 'dd MMM yyyy, HH:mm'
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd MMM yyyy, HH:mm').format(dateTime);
  }

  /// Format time to 'HH:mm'
  static String formatTime(DateTime time) {
    return DateFormat('HH:mm').format(time);
  }

  /// Format date to 'EEEE, dd MMM yyyy'
  static String formatDateWithDay(DateTime date) {
    return DateFormat('EEEE, dd MMM yyyy').format(date);
  }

  /// Get time until event
  static String getTimeUntilEvent(DateTime eventDate) {
    final now = DateTime.now();
    final difference = eventDate.difference(now);

    if (difference.inDays > 0) {
      return '${difference.inDays} days away';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours away';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes away';
    } else {
      return 'Today';
    }
  }

  /// Check if event is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  /// Check if event is in the past
  static bool isPast(DateTime date) {
    return date.isBefore(DateTime.now());
  }

  /// Check if event is upcoming
  static bool isUpcoming(DateTime date) {
    return date.isAfter(DateTime.now());
  }
}
