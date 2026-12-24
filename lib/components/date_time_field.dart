import 'package:material_ui/material_ui.dart';
import 'package:sahayak/formatters.dart';
import 'package:sahayak/meeting_constants.dart';

class DateTimeField extends StatelessWidget {
  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  const DateTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  void pick(BuildContext context) async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: value.subtract(kDatePickerRange),
      lastDate: value.add(kDatePickerRange),
    );
    if (date == null || !context.mounted) return;

    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(value),
    );
    if (time == null) return;

    onChanged(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(formatLocalDateTime(value)),
      trailing: const Icon(Icons.edit_calendar),
      onTap: () => pick(context),
    );
  }
}
