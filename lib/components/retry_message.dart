import 'package:material_ui/material_ui.dart';
import 'package:sahayak/constants.dart';

class RetryMessage extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const RetryMessage({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(message, style: kErrorStyle),
          kFieldGap,
          ElevatedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
