import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/models/lookup.dart';

class LookupDropdown extends StatelessWidget {
  final String label;
  final List<LookupItem> items;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? requiredMessage;

  const LookupDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
    this.requiredMessage,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      // A new key resets the field when its value is cleared from outside (state changed)
      key: ValueKey(value),
      initialValue: value,
      isExpanded: true,
      decoration: kInputDecoration.copyWith(labelText: label),
      items: [
        for (LookupItem item in items)
          DropdownMenuItem(value: item.id, child: Text(item.label)),
      ],
      onChanged: onChanged,
      validator: (value) => value == null ? requiredMessage : null,
    );
  }
}
