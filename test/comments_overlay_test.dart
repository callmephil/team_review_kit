import 'dart:developer';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_review_kit/team_review_kit.dart';

import 'support/comments_harness.dart';
import 'support/save_button.dart';

/// A release build keeps no code lines, and neither does a run with
/// `--no-track-widget-creation`, which stands in for one.
final bool _hasCodeLines = CreationLocation.of(const SizedBox()) != null;

/// Where [code] is written in the sample page, as an anchor names it.
(String?, int?) _lineOf(String code) {
  if (!_hasCodeLines) return (null, null);
  const file = 'test/support/orders_page.dart';
  final lines = File(file).readAsLinesSync();

  return (file, lines.indexWhere((line) => line.contains(code)) + 1);
}

Future<void> _startSelecting(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel(kStrings.addComment));
  await tester.pumpAndSettle();
}

Future<CommentAnchor> _pickAt(
  WidgetTester tester,
  CommentsHarness harness,
  Offset point,
) async {
  await _startSelecting(tester);
  await tester.tapAt(point);
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel(kStrings.close));
  await tester.pumpAndSettle();

  final [..., latest] = harness.picked;

  return latest;
}

void main() {
  testWidgets('an element gives its name, key, place and code line', (
    tester,
  ) async {
    final harness = CommentsHarness();
    await tester.pumpWidget(harness.app());
    final title = find.text('Orders');
    final anchor = await _pickAt(tester, harness, tester.getCenter(title));

    expect(anchor.kind, CommentAnchorKind.element);
    expect(anchor.screen, '/orders');
    expect(anchor.elementName, 'Text');
    expect(anchor.elementKey, 'title');
    expect(anchor.text, 'Orders');
    expect(anchor.ancestors, ['OrdersPage', 'Scaffold']);
    expect(
      anchor.rect.center,
      within(distance: 1, from: tester.getCenter(title)),
    );
    expect(anchor.screenSize, const Size(800, 600));
    expect((
      anchor.codeFile,
      anchor.codeLine,
    ), _lineOf("const Text('Orders', key"));
    expect(anchor.codeColumn, _hasCodeLines ? isPositive : isNull);
  });

  testWidgets("the app's own widget is kept around Flutter's", (tester) async {
    final harness = CommentsHarness();
    await tester.pumpWidget(harness.app());
    final button = tester.getRect(find.byType(FilledButton));
    final anchor = await _pickAt(
      tester,
      harness,
      button.centerLeft + const Offset(8, 0),
    );

    expect(anchor.elementName, 'SaveButton');
    expect(anchor.elementKey, 'save');
    expect(anchor.text, 'Save');
    expect((
      anchor.codeFile,
      anchor.codeLine,
    ), _lineOf('SaveButton(key: const ValueKey'));
    expect(harness.saves, 0);
  });

  testWidgets('what ignores touches can still be picked', (tester) async {
    final harness = CommentsHarness();
    await tester.pumpWidget(harness.app());
    final anchor = await _pickAt(
      tester,
      harness,
      tester.getCenter(find.byType(Card)),
    );

    expect((anchor.elementName, anchor.elementKey), ('Card', 'ornament'));
  });

  testWidgets('a field gives its label and never what was typed', (
    tester,
  ) async {
    final harness = CommentsHarness();
    await tester.pumpWidget(harness.app());
    await tester.enterText(find.byType(TextField), 'sam@example.com');
    final anchor = await _pickAt(
      tester,
      harness,
      tester.getCenter(find.byType(TextField)),
    );

    expect((anchor.elementName, anchor.text), ('TextField', 'Email'));
  });

  testWidgets('a label repeating what was typed is left out', (tester) async {
    final picked = <CommentAnchor>[];
    final backend = sharedComments().backendOf(kSam.id);
    final typed = TextEditingController(text: '4821');
    addTearDown(typed.dispose);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => CommentsOverlay(
          person: kSam,
          backend: backend,
          currentScreen: () => null,
          isEnabled: true,
          onPicked: picked.add,
          child: child!,
        ),
        home: Scaffold(
          body: Column(
            children: [
              const SizedBox(height: 60),
              TextField(controller: typed),
              const Text('48'),
            ],
          ),
        ),
      ),
    );
    await _startSelecting(tester);
    await tester.tapAt(tester.getCenter(find.text('48')));

    final [anchor] = picked;
    expect((anchor.elementName, anchor.text), ('Text', null));
  });

  testWidgets("choosing a place closes the app's keyboard", (tester) async {
    await tester.pumpWidget(CommentsHarness().app());
    await tester.showKeyboard(find.byType(TextField));
    final wasOpen = tester.testTextInput.isVisible;
    await _startSelecting(tester);

    expect((wasOpen, tester.testTextInput.isVisible), (true, false));
  });

  testWidgets('an area is what the finger dragged over', (tester) async {
    final harness = CommentsHarness();
    await tester.pumpWidget(harness.app());
    await _startSelecting(tester);
    await tester.tap(find.text(kStrings.area));
    await tester.pump();
    await tester.tapAt(const Offset(200, 200));
    expect(harness.picked, isEmpty, reason: 'a tap covers no area');

    await tester.dragFrom(const Offset(300, 300), const Offset(-200, -100));
    await tester.pumpAndSettle();
    final [anchor] = harness.picked;

    expect(anchor.kind, CommentAnchorKind.area);
    expect(anchor.rect, const Rect.fromLTRB(100, 200, 300, 300));
    expect(anchor.elementName, 'OrdersPage');
    expect(
      anchor.codeFile,
      _hasCodeLines ? 'test/support/comments_harness.dart' : null,
    );
  });

  testWidgets('the whole screen is picked in one tap', (tester) async {
    final harness = CommentsHarness();
    await tester.pumpWidget(harness.app());
    await _startSelecting(tester);
    await tester.tap(find.text(kStrings.screen));
    await tester.pumpAndSettle();
    final [anchor] = harness.picked;

    expect(anchor.kind, CommentAnchorKind.screen);
    expect(anchor.rect, Offset.zero & const Size(800, 600));
    expect((anchor.elementName, anchor.text), ('OrdersPage', null));
  });

  testWidgets('touches reach the app only while nothing is being selected', (
    tester,
  ) async {
    final harness = CommentsHarness();
    await tester.pumpWidget(harness.app());
    final saves = <int>[];
    await tester.tap(find.byType(SaveButton));
    saves.add(harness.saves);
    await _startSelecting(tester);
    await tester.tapAt(tester.getCenter(find.byType(SaveButton)));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(kStrings.close));
    await tester.pumpAndSettle();
    saves.add(harness.saves);
    await tester.tap(find.byType(SaveButton));
    saves.add(harness.saves);

    expect(saves, [1, 1, 2]);
  });

  testWidgets('an element inside a sheet can be picked', (tester) async {
    final harness = CommentsHarness();
    await tester.pumpWidget(harness.app());
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final anchor = await _pickAt(
      tester,
      harness,
      tester.getCenter(find.text('In the sheet')),
    );

    expect(find.text('In the sheet'), findsOneWidget);
    expect((anchor.elementName, anchor.text), ('Text', 'In the sheet'));
    expect((
      anchor.codeFile,
      anchor.codeLine,
    ), _lineOf("Center(child: Text('In the sheet'"));
  });

  testWidgets('the tool never picks its own parts', (tester) async {
    final harness = CommentsHarness();
    await tester.pumpWidget(harness.app());
    final button = tester.getCenter(find.bySemanticsLabel(kStrings.addComment));
    await _pickAt(tester, harness, button);
    await _startSelecting(tester);
    final bar = tester.getCenter(find.text(kStrings.area));
    // Pressed elsewhere, then moved to where the bar was.
    final press = await tester.startGesture(const Offset(20, 20));
    await press.moveTo(bar);
    await press.up();
    await tester.pumpAndSettle();

    expect(harness.picked.map((it) => it.elementName), [
      'OrdersPage',
      'OrdersPage',
    ]);
  });

  testWidgets('cancel and Escape leave without picking', (tester) async {
    final harness = CommentsHarness();
    await tester.pumpWidget(harness.app());
    await _startSelecting(tester);
    await tester.tap(find.bySemanticsLabel(kStrings.cancel));
    await tester.pumpAndSettle();
    expect(find.text(kStrings.area), findsNothing);

    await _startSelecting(tester);
    await tester.sendKeyEvent(.escape);
    await tester.pumpAndSettle();

    expect(find.text(kStrings.elementHint), findsNothing);
    expect(harness.picked, isEmpty);
  });

  for (final kind in [kStrings.element, kStrings.area]) {
    testWidgets('a finger held through Escape picks no $kind', (tester) async {
      final harness = CommentsHarness();
      await tester.pumpWidget(harness.app());
      await _startSelecting(tester);
      await tester.tap(find.text(kind));
      await tester.pump();
      final press = await tester.startGesture(const Offset(100, 200));
      await press.moveTo(const Offset(200, 300));
      await tester.sendKeyEvent(.escape);
      await tester.pumpAndSettle();
      await press.moveTo(const Offset(300, 400));
      await press.up();
      await tester.pumpAndSettle();

      expect(harness.picked, isEmpty);
      expect(find.bySemanticsLabel(kStrings.addComment), findsOneWidget);
    });
  }

  testWidgets('a finger held while another cancels picks nothing', (
    tester,
  ) async {
    final harness = CommentsHarness();
    await tester.pumpWidget(harness.app());
    await _startSelecting(tester);
    final cancel = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel(kStrings.cancel)),
    );
    final press = await tester.startGesture(const Offset(100, 200));
    await cancel.up();
    await tester.pumpAndSettle();
    expect(find.text(kStrings.area), findsNothing);
    await press.up();
    await tester.pumpAndSettle();

    expect(harness.picked, isEmpty);
  });

  testWidgets('a press the system takes back after Escape is harmless', (
    tester,
  ) async {
    final harness = CommentsHarness();
    await tester.pumpWidget(harness.app());
    await _startSelecting(tester);
    final press = await tester.startGesture(const Offset(100, 200));
    await tester.sendKeyEvent(.escape);
    await tester.pumpAndSettle();
    await press.cancel();

    expect(harness.picked, isEmpty);
  });

  testWidgets('the button moves where it is dragged and stays on screen', (
    tester,
  ) async {
    await tester.pumpWidget(CommentsHarness().app());
    final button = find.bySemanticsLabel(kStrings.addComment);
    final places = [tester.getRect(button)];
    for (final by in const [Offset(-300, -100), Offset(-3000, -3000)]) {
      await tester.drag(button, by);
      await tester.pump();
      places.add(tester.getRect(button));
    }
    final [start, moved, corner] = places;

    expect(moved.left, lessThan(start.left - 200));
    expect(corner.topLeft, const Offset(12, 12));
    expect(corner.size, const Size.square(44));
  });

  testWidgets('every control is named and big enough to touch', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(CommentsHarness().app());
    await _startSelecting(tester);
    for (final label in [
      kStrings.element,
      kStrings.area,
      kStrings.screen,
      kStrings.cancel,
    ]) {
      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(node.flagsCollection.isButton, isTrue, reason: label);
      expect(node.rect.shortestSide, greaterThanOrEqualTo(44), reason: label);
    }
    semantics.dispose();
  });

  testWidgets('without a person or when off, only the app is there', (
    tester,
  ) async {
    final harness = CommentsHarness();
    await tester.pumpWidget(harness.app());
    await tester.enterText(find.byType(TextField), 'kept');
    await tester.pumpWidget(harness.app(isSignedIn: false));
    expect(find.bySemanticsLabel(kStrings.addComment), findsNothing);
    await tester.pumpWidget(harness.app(isEnabled: false));

    expect(
      find.descendant(
        of: find.byType(CommentsOverlay),
        matching: find.bySemanticsLabel(kStrings.addComment),
      ),
      findsNothing,
    );
    expect(find.text('kept'), findsOneWidget, reason: "the app's state stays");
  });

  testWidgets('the app can replace the words', (tester) async {
    await tester.pumpWidget(
      CommentsHarness().app(
        strings: const CommentsStrings(addComment: 'Commenter'),
      ),
    );

    expect(find.bySemanticsLabel('Commenter'), findsOneWidget);
  });
}
