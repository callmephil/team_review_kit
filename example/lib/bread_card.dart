import 'package:material_ui/material_ui.dart';

class BreadCard extends StatelessWidget {
  const new({
    required this.name,
    required this.about,
    required this.price,
    super.key,
  });

  final String name;
  final String about;
  final String price;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const Icon(Icons.bakery_dining_outlined),
      title: Text(name),
      subtitle: Text(about),
      trailing: Text(price),
    ),
  );
}
