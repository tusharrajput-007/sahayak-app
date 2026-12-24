import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';
import 'package:sahayak/formatters.dart';

class NumberCard extends StatelessWidget {
  final String label;
  final int? value;

  const NumberCard({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            value == null
                ? const Text(kNoReports, style: kSmallGreyStyle)
                : Text(formatNumber(value!), style: kNumberStyle),
            Text(label, style: kSmallGreyStyle),
          ],
        ),
      ),
    );
  }
}
