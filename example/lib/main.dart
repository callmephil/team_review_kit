import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:team_review_kit/team_review_kit.dart';
import 'package:team_review_kit/testing.dart';
import 'package:team_review_kit_example/bakery_comments.dart';
import 'package:team_review_kit_example/demo_controls.dart';
import 'package:team_review_kit_example/order_page.dart';

void main() => runApp(ExampleApp(store: BakeryComments.sample()));

/// Keeps the comments in memory, and prints each picked place as a comment
/// would keep it.
class ExampleApp extends StatefulWidget {
  const new({required this.store, super.key});

  final MemoryComments store;

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  static const _seed = Color(0xFFB4532A);

  /// One per person for as long as the app runs, as the overlay asks.
  late final Map<String, CommentsBackend> _backends = {
    for (final person in BakeryComments.people)
      person.id: widget.store.backendOf(person.id),
  };
  String _signedInId = BakeryComments.sam.id;

  static void _print(CommentAnchor anchor) =>
      debugPrint('ANCHOR ${jsonEncode(anchor.toJson())}');

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Bakery',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: _seed),
    darkTheme: ThemeData(colorSchemeSeed: _seed, brightness: .dark),
    builder: (context, page) => CommentsOverlay(
      person: widget.store.person(_signedInId),
      backend: _backends[_signedInId]!,
      currentScreen: () => '/order',
      isEnabled: true,
      onPicked: _print,
      appVersion: '1.4.0 (12)',
      device: 'Example phone',
      child: page ?? const SizedBox.shrink(),
    ),
    home: OrderPage(
      demo: DemoControls(
        store: widget.store,
        people: BakeryComments.people,
        signedInId: _signedInId,
        onSignedIn: (id) => setState(() => _signedInId = id),
      ),
    ),
  );
}
