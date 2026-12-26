import 'package:material_ui/material_ui.dart';
import 'package:team_review_kit_example/pickup_sheet.dart';

class OrderButton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: () => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const PickupSheet(),
    ),
    child: const Text('Choose a pickup time'),
  );
}
