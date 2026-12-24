import 'package:intl/intl.dart';

String formatDateTime(String isoDate) {
  return formatLocalDateTime(DateTime.parse(isoDate).toLocal());
}

String formatLocalDateTime(DateTime date) {
  return DateFormat('dd-MMM-yyyy, hh:mm a').format(date);
}

String formatNumber(int number) {
  return NumberFormat.decimalPattern('en_IN').format(number);
}
