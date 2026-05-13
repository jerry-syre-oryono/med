import 'package:intl/intl.dart';

String formatTimeOfDay(String timeOfDay) {
  // Input "08:00" -> "8:00 AM"
  final parts = timeOfDay.split(':');
  final hour = int.parse(parts[0]);
  final minute = int.parse(parts[1]);
  final dateTime = DateTime(0, 1, 1, hour, minute);
  return DateFormat('h:mm a').format(dateTime);
}

String formatDate(DateTime date) {
  return DateFormat('MMM d, yyyy').format(date);
}

bool isToday(DateTime date) {
  final now = DateTime.now();
  return date.year == now.year && date.month == now.month && date.day == now.day;
}