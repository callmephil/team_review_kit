import 'package:material_ui/material_ui.dart';

import 'save_button.dart';

/// A page of an imaginary shop, with one of each kind of thing to pick.
class OrdersPage extends StatelessWidget {
  const new({required this.onSaved, super.key});

  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        const SizedBox(height: 60),
        const Text('Orders', key: ValueKey('title')),
        const Row(children: [Icon(Icons.star), Text('Best seller')]),
        SaveButton(key: const ValueKey('save'), onPressed: onSaved),
        const TextField(
          key: ValueKey('email'),
          decoration: InputDecoration(labelText: 'Email'),
          onChanged: _ignore,
        ),
        const IgnorePointer(
          child: SizedBox(
            width: 200,
            height: 40,
            child: Card(key: ValueKey('ornament')),
          ),
        ),
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => const SizedBox(
                height: 300,
                width: .infinity,
                child: Center(child: Text('In the sheet')),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ],
    ),
  );
}

void _ignore(String _) => debugPrint('Typed');
