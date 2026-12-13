import 'package:intl/intl.dart';

class DateTimeUtils {
  static final DateFormat _displayFormatter = DateFormat('MMM d, yyyy, h:mm a');

  static String formatTimestamp(int millis) {
    return _displayFormatter.format(DateTime.fromMillisecondsSinceEpoch(millis));
  }
}
