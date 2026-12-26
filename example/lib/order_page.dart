import 'package:material_ui/material_ui.dart';
import 'package:team_review_kit_example/bread_card.dart';
import 'package:team_review_kit_example/order_button.dart';

/// Tomorrow's bread, chosen and ordered on one page.
class OrderPage extends StatelessWidget {
  const new({required this.demo, super.key});

  /// Shown under the order, to try the comments with.
  final Widget demo;

  static const List<({String about, String name, String price})> _breads = [
    (name: 'Country loaf', about: 'Dark crust, 900 g', price: r'$7.50'),
    (name: 'Rye with seeds', about: 'Dense and sour, 700 g', price: r'$6.80'),
    (name: 'Olive ciabatta', about: 'Best on the day, 400 g', price: r'$5.20'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Order for tomorrow')),
    body: ListView(
      padding: const .all(16),
      children: [
        for (final bread in _breads)
          BreadCard(
            key: ValueKey(bread.name),
            name: bread.name,
            about: bread.about,
            price: bread.price,
          ),
        const SizedBox(height: 16),
        TextField(
          key: const ValueKey('note'),
          decoration: const InputDecoration(
            labelText: 'Note for the baker',
            border: OutlineInputBorder(),
          ),
          onChanged: debugPrint,
        ),
        const SizedBox(height: 24),
        const OrderButton(key: ValueKey('order')),
        const SizedBox(height: 32),
        demo,
      ],
    ),
  );
}
