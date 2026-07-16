import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _shortDate = DateFormat('MMM d, yyyy');
  static final DateFormat _time = DateFormat('h:mm a');
  static final DateFormat _dateTime = DateFormat('MMM d, yyyy - h:mm a');

  static String formatDate(DateTime value) => _shortDate.format(value);
  static String shortDate(DateTime value) => _shortDate.format(value);

  static String formatTime(DateTime value) => _time.format(value);
  static String time(DateTime value) => _time.format(value);

  static String formatDateTime(DateTime value) => _dateTime.format(value);
}
