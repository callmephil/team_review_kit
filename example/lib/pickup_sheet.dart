import 'package:material_ui/material_ui.dart';

class PickupSheet extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: .min,
      children: [
        for (final time in const ['7:30', '9:00', '12:00'])
          ListTile(title: Text(time), onTap: () => Navigator.of(context).pop()),
      ],
    ),
  );
}
