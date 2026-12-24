import 'package:intl/intl.dart';

String formatDateTime(String isoDate) {
  DateTime date = DateTime.parse(isoDate).toLocal();
  return DateFormat('dd-MMM-yyyy, hh:mm a').format(date);
}

String formatNumber(int number) {
  return NumberFormat.decimalPattern('en_IN').format(number);
}
