import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_review_kit/src/ui/docked_card.dart';
import 'package:team_review_kit/src/ui/selection_outline.dart';

import 'support/comments_harness.dart';

const _kNormal = Size(420, 912);
const _kSmall = Size(320, 568);
const _kKeyboard = 253.0;
const ValueKey<String> _kLabel = ValueKey('title');

/// Where the element's middle is, from the top (0) to the foot (1).
const Map<String, double> _kHeights = {
  'top': 0.12,
  'middle': 0.5,
  'just below the middle': 0.51,
  'bottom': 0.95,
};

/// A page with one element, [height] tall, with its middle at [at].
class _PlaceInSightTest extends StatelessWidget {
  const new({this.at = 0.5, this.height = 24, this.width = 90});

  final double at;
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: false,
    body: Align(
      alignment: Alignment(0, at * 2 - 1),
      child: SizedBox(
        width: width,
        height: height,
        child: const Text('Orders', key: _kLabel),
      ),
    ),
  );
}

void _useScreen(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(top: 40, bottom: 20)
    ..viewPadding = const FakeViewPadding(top: 40, bottom: 20);
  addTearDown(tester.view.reset);
}

extension _PlaceInSightHands on WidgetTester {
  Rect get card => getRect(
    find.descendant(
      of: find.byType(DockedCard),
      matching: find.byType(ClipRRect),
    ),
  );

  Rect get labelBox => getRect(find.byKey(_kLabel));

  /// The element with its outline and the name on it.
  Rect get outlined => SelectionOutline.spaceOf(
    widget<SelectionOutline>(find.byType(SelectionOutline)).selection,
    top: 40,
  );

  Future<void> openOn(Size size, Widget page) async {
    _useScreen(this, size);
    final harness = CommentsHarness(store: sharedComments([sampleComment()]));
    await pumpWidget(harness.app(home: page));
    await pumpAndSettle();
    await openPanel(openHere: 1);
    await openComment('Too small');
  }

  Future<void> pickOn(Size size, Widget page) async {
    _useScreen(this, size);
    await pumpWidget(CommentsHarness().app(home: page));
    await pumpAndSettle();
    await pick(find.byKey(_kLabel));
  }

  Future<void> raiseKeyboard() async {
    view
      ..viewInsets = const FakeViewPadding(bottom: _kKeyboard)
      ..padding = const FakeViewPadding(top: 40);
    await pumpAndSettle();
  }

  void expectInSight() {
    expect(card.overlaps(outlined), isFalse, reason: '$card on $outlined');
    expect(card.contains(getCenter(field())), isTrue);
  }
}

void main() {
  for (final (phone, size) in [('normal', _kNormal), ('small', _kSmall)]) {
    for (final MapEntry(key: place, value: at) in _kHeights.entries) {
      testWidgets('an opened comment leaves its element at the $place of a '
          '$phone phone in sight', (tester) async {
        await tester.openOn(size, _PlaceInSightTest(at: at));

        tester.expectInSight();
        expect(find.text(kStrings.placeOutlined), findsOneWidget);
        await tester.write('Test');
        await tester.tapOn(kStrings.send);
        expect(find.text('Test'), findsOneWidget);
      });

      testWidgets('a new comment leaves the element picked at the $place of a '
          '$phone phone in sight', (tester) async {
        // The bar with the choices lies over the foot of the screen.
        await tester.pickOn(size, _PlaceInSightTest(at: min(at, 0.72)));

        tester.expectInSight();
      });
    }
  }

  testWidgets('on a normal phone the keyboard leaves room for both', (
    tester,
  ) async {
    await tester.openOn(_kNormal, const _PlaceInSightTest());
    await tester.raiseKeyboard();
    tester.expectInSight();
    expect(find.text(kStrings.placeOutlined), findsOneWidget);
    await tester.tapOn(kStrings.back);
    await tester.tapOn(kStrings.close);
    await tester.pick(find.byKey(_kLabel));

    tester.expectInSight();
  });

  testWidgets('when the keyboard takes the room, the words say it is covered, '
      'and it is outlined in sight again after', (tester) async {
    await tester.openOn(_kSmall, const _PlaceInSightTest());
    await tester.raiseKeyboard();
    expect(tester.card.overlaps(tester.labelBox), isTrue);
    expect(find.text(kStrings.placeCovered), findsOneWidget);
    expect(find.text(kStrings.placeOutlined), findsNothing);

    tester.view
      ..resetViewInsets()
      ..padding = const FakeViewPadding(top: 40, bottom: 20);
    await tester.pumpAndSettle();
    tester.expectInSight();
    expect(find.text(kStrings.placeOutlined), findsOneWidget);
  });

  testWidgets('an element behind the keyboard is not said to be in sight', (
    tester,
  ) async {
    await tester.openOn(_kNormal, const _PlaceInSightTest(at: 0.95));
    await tester.raiseKeyboard();

    expect(tester.card.overlaps(tester.labelBox), isFalse);
    expect(find.text(kStrings.placeCovered), findsOneWidget);
  });

  testWidgets('an element too large to leave room is said to be covered', (
    tester,
  ) async {
    await tester.openOn(
      _kNormal,
      const _PlaceInSightTest(height: 700, width: 400),
    );

    expect(tester.card.overlaps(tester.labelBox), isTrue);
    expect(find.text(kStrings.placeCovered), findsOneWidget);
    expect(find.text(kStrings.placeOutlined), findsNothing);
  });

  testWidgets('an element scrolled under the card is said to be covered', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.openOn(
      _kNormal,
      Scaffold(
        body: ListView(
          controller: scroll,
          children: const [
            SizedBox(height: 700),
            Text('Orders', key: _kLabel),
            SizedBox(height: 2000),
          ],
        ),
      ),
    );
    final before = tester.card;
    expect(find.text(kStrings.placeOutlined), findsOneWidget);
    scroll.jumpTo(500);
    await tester.pumpAndSettle();

    expect(tester.card, before, reason: 'the card does not follow a scroll');
    expect(find.text(kStrings.placeCovered), findsOneWidget);
  });

  for (final (name, width) in [('narrow', 90.0), ('full-width', 1000.0)]) {
    testWidgets('on a tablet a $name element stays in sight', (tester) async {
      await tester.openOn(
        const Size(1024, 1366),
        _PlaceInSightTest(width: width),
      );

      tester.expectInSight();
      expect(find.text(kStrings.placeOutlined), findsOneWidget);
    });
  }
}
