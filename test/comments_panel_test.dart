import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_review_kit/src/ui/docked_card.dart';
import 'package:team_review_kit/src/ui/selection_outline.dart';
import 'package:team_review_kit/team_review_kit.dart';
import 'package:team_review_kit/testing.dart';

import 'support/comments_harness.dart';
import 'support/manual_backend.dart';
import 'support/orders_page.dart';
import 'support/save_button.dart';

/// Shows both people the same comments, each on a phone of their own.
Future<MemoryComments> _pumpBoth(
  WidgetTester tester, [
  List<AppComment> comments = const [],
]) async {
  await tester.binding.setSurfaceSize(
    Size(TwoPhones.screen.width * 2, TwoPhones.screen.height),
  );
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final store = sharedComments(comments);
  await tester.pumpWidget(
    TwoPhones(
      first: CommentsHarness(store: store),
      second: CommentsHarness(store: store, person: kAna),
    ),
  );
  await tester.pumpAndSettle();

  return store;
}

Future<CommentsHarness> _pumpOne(
  WidgetTester tester, {
  List<AppComment> comments = const [],
  Widget? home,
}) async {
  final harness = CommentsHarness(store: sharedComments(comments));
  await tester.pumpWidget(harness.app(home: home));
  await tester.pumpAndSettle();

  return harness;
}

void _usePhone(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('a pick opens a composer that names the place and sends', (
    tester,
  ) async {
    final harness = await _pumpOne(tester);
    await tester.pick(find.text('Orders'));
    expect(find.text('“Orders” · Text'), findsOneWidget);

    await tester.write('  Make it bigger ');
    await tester.tapOn(kStrings.send);
    final [sent] = harness.store.comments;
    final [picked] = harness.picked;

    expect(sent.body, 'Make it bigger');
    expect(sent.author.id, kSam.id);
    expect(sent.anchor.toJson(), picked.toJson());
    expect((sent.appVersion, sent.device), ('2.1.0 (7)', 'Pixel 9'));
    expect(find.text(kStrings.newComment), findsNothing);
    expect(
      find.bySemanticsLabel(kStrings.showComments(1)),
      findsOneWidget,
      reason: 'the button counts it',
    );
  });

  for (final failure in MemoryFailure.values) {
    testWidgets('a comment that fails (${failure.name}) is sent again once', (
      tester,
    ) async {
      final harness = await _pumpOne(tester);
      final store = harness.store..nextFailure.value = failure;
      await tester.pick(find.text('Orders'));
      await tester.write('Make it bigger');
      await tester.tapOn(kStrings.send);
      final afterFailure = store.comments.map((it) => it.id).toList();

      expect(find.text(kStrings.sendFailed), findsOneWidget);
      expect(find.text('Make it bigger'), findsOneWidget);

      await tester.tapOn(kStrings.retry);

      final [sent] = store.comments;
      expect(sent.body, 'Make it bigger');
      expect(afterFailure, failure == .refused ? isEmpty : [sent.id]);
      expect(find.text(kStrings.newComment), findsNothing);
    });

    testWidgets('a reply that fails (${failure.name}) is sent again once', (
      tester,
    ) async {
      final harness = await _pumpOne(tester, comments: [sampleComment()]);
      final store = harness.store;
      await tester.openPanel(openHere: 1);
      await tester.openComment('Too small');
      await tester.write('How big?');
      store.nextFailure.value = failure;
      await tester.tapOn(kStrings.send);
      final afterFailure = [
        for (final comment in store.comments)
          for (final reply in comment.replies) reply.id,
      ];

      expect(find.text(kStrings.sendFailed), findsOneWidget);
      expect(
        tester.widget<EditableText>(tester.field()).controller.text,
        'How big?',
      );

      await tester.tapOn(kStrings.retry);
      final [AppComment(replies: [reply])] = store.comments;

      expect(reply.body, 'How big?');
      expect(afterFailure, failure == .refused ? isEmpty : [reply.id]);
      expect(
        tester.widget<EditableText>(tester.field()).controller.text,
        isEmpty,
      );
    });
  }

  testWidgets('a retry with other words keeps the last words', (tester) async {
    final harness = await _pumpOne(tester);
    harness.store.nextFailure.value = .answerLost;
    await tester.pick(find.text('Orders'));
    await tester.write('Biger');
    await tester.tapOn(kStrings.send);
    await tester.write('Bigger');
    await tester.tapOn(kStrings.retry);

    final [sent] = harness.store.comments;
    expect(sent.body, 'Bigger');
  });

  testWidgets('a send shows it is waiting, and a second tap sends nothing', (
    tester,
  ) async {
    final harness = await _pumpOne(tester);
    harness.store.delay = const Duration(seconds: 2);
    await tester.pick(find.text('Orders'));
    await tester.write('Bigger');
    await tester.tap(find.text(kStrings.send));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(kStrings.sending));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(harness.store.comments, hasLength(1));
  });

  testWidgets('closing the composer asks before it drops any text', (
    tester,
  ) async {
    await _pumpOne(tester);
    await tester.pick(find.text('Orders'));
    await tester.write('Bigger');
    await tester.tapOn(kStrings.close);
    expect(find.text(kStrings.discardQuestion), findsOneWidget);
    await tester.tapOn(kStrings.keepWriting);
    expect(find.text('Bigger'), findsOneWidget);

    await tester.tapOn(kStrings.close);
    await tester.tapOn(kStrings.discard);

    expect(find.text('Bigger'), findsNothing);
  });

  testWidgets('a reply that fails after the panel closed is still there', (
    tester,
  ) async {
    final harness = await _pumpOne(tester, comments: [sampleComment()]);
    await tester.openPanel(openHere: 1);
    await tester.openComment('Too small');
    await tester.write('How big?');
    harness.store
      ..delay = const Duration(seconds: 1)
      ..nextFailure.value = .refused;
    await tester.tap(find.text(kStrings.send));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(kStrings.close));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.openPanel(openHere: 1);
    await tester.openComment('Too small');

    expect(find.text('How big?'), findsOneWidget);
    expect(find.text(kStrings.sendFailed), findsOneWidget);
  });

  testWidgets("another person's comment appears without a refresh", (
    tester,
  ) async {
    await _pumpBoth(tester);
    await tester.openPanel(who: kAna);
    expect(tester.within(find.text(kStrings.noneOpenHere), kAna), findsOne);

    await tester.pick(find.text('Orders'), who: kSam);
    await tester.write('Bigger', who: kSam);
    await tester.tapOn(kStrings.send, who: kSam);

    expect(tester.within(find.text('Bigger'), kAna), findsOneWidget);
    expect(tester.within(find.text('Sam'), kAna), findsOneWidget);
  });

  testWidgets('this screen comes first, then the others, open or resolved', (
    tester,
  ) async {
    final harness = await _pumpOne(
      tester,
      comments: [
        sampleComment(id: 'a', body: 'Here, old'),
        sampleComment(
          id: 'b',
          body: 'Elsewhere, newest',
          screen: '/profile',
          createdAt: .utc(2026, 3, 9),
        ),
        sampleComment(id: 'c', body: 'Here, new', createdAt: .utc(2026, 3, 5)),
        sampleComment(
          id: 'd',
          body: 'Here, done',
          resolvedAt: .utc(2026, 3, 6),
          resolvedBy: kAna,
        ),
      ],
    );
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.openPanel(openHere: 2);
    double topOf(String body) => tester.getTopLeft(find.text(body)).dy;

    expect(topOf('Here, new'), lessThan(topOf('Here, old')));
    expect(find.text('Elsewhere, newest'), findsNothing);
    expect(find.text('Here, done'), findsNothing);

    await tester.tapOn(kStrings.allScreens);
    expect(topOf('Here, old'), lessThan(topOf('Elsewhere, newest')));
    expect(find.text('/profile'), findsOneWidget);

    await tester.tapOn(kStrings.resolved);
    expect(find.text('Here, done'), findsOneWidget);
    expect(find.text('Here, new'), findsNothing);

    await tester.tapOn(kStrings.open);
    await tester.tapOn(kStrings.thisScreen);
    harness.screen.value = '/profile';
    tester.binding.scheduleFrame();
    await tester.pumpAndSettle();
    expect(
      find.text('Elsewhere, newest'),
      findsOneWidget,
      reason: 'the list follows the app to another screen',
    );
  });

  testWidgets('a comment names the app version it was written in', (
    tester,
  ) async {
    await _pumpOne(
      tester,
      comments: [
        sampleComment(
          appVersion: '2.1.0 (7)',
          replies: [
            CommentReply(
              id: 'r1',
              author: kAna,
              body: 'Fixed',
              createdAt: .utc(2026, 3, 5),
            ),
          ],
        ),
        sampleComment(id: 'c2', body: 'From an unnamed build'),
      ],
    );
    await tester.openPanel(openHere: 2);
    final version = find.text('Version 2.1.0 (7)');
    final shown = [version.evaluate().length];
    await tester.openComment('Too small');
    shown.add(version.evaluate().length);

    expect(shown, [1, 1], reason: 'in the list, then in the thread');
    expect(find.textContaining('Version'), findsOneWidget);
  });

  testWidgets('a comment says who, when, whether edited, and its state', (
    tester,
  ) async {
    final written = DateTime(2025, 3, 4, 15, 5);
    final resolved = DateTime(2025, 3, 6, 9, 30);
    await _pumpOne(
      tester,
      comments: [
        sampleComment(id: 'open', body: 'Still open', createdAt: written),
        sampleComment(
          id: 'done',
          body: 'All done',
          author: kAna,
          createdAt: written,
          updatedAt: written.add(const Duration(minutes: 1)),
          resolvedAt: resolved,
          resolvedBy: kSam,
        ),
      ],
    );
    const resolvedBySam = 'Resolved by Sam · Mar 6, 2025, 9:30 AM';
    await tester.openPanel(openHere: 1);
    // One is the filter, the other is on the comment.
    expect(
      find.descendant(
        of: find.byType(DockedCard),
        matching: find.text(kStrings.open),
      ),
      findsNWidgets(2),
    );
    expect(find.text('Sam'), findsOneWidget);
    expect(find.text('Mar 4, 2025, 3:05 PM'), findsOneWidget);
    expect(find.text(kStrings.edited), findsNothing);

    await tester.tapOn(kStrings.resolved);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text(kStrings.edited), findsOneWidget);
    final shown = [find.text(resolvedBySam).evaluate().length];
    await tester.openComment('All done');
    shown.add(find.text(resolvedBySam).evaluate().length);

    expect(shown, [1, 1], reason: 'in the list, then in the thread');
  });

  testWidgets('two people hold a conversation', (tester) async {
    await _pumpBoth(tester, [sampleComment()]);
    for (final who in [kSam, kAna]) {
      await tester.openPanel(who: who, openHere: 1);
      await tester.openComment('Too small', who: who);
      expect(tester.field(who: who), findsOneWidget);
    }
    for (final (who, words) in [
      (kAna, 'How big?'),
      (kSam, 'Twice as big'),
      (kAna, 'Done'),
    ]) {
      await tester.write(words, who: who);
      await tester.tapOn(kStrings.send, who: who);
    }

    for (final who in [kSam, kAna]) {
      final tops = [
        for (final words in ['How big?', 'Twice as big', 'Done'])
          tester
              .getTopLeft(
                tester.within(find.text(words, skipOffstage: false), who),
              )
              .dy,
      ];
      expect(tops, [...tops]..sort(), reason: 'oldest first for ${who.id}');
      expect(
        tester.within(find.text('Ana', skipOffstage: false), who),
        findsNWidgets(2),
      );
      expect(
        tester.within(find.textContaining('Today', skipOffstage: false), who),
        findsNWidgets(3),
      );
    }
  });

  testWidgets('anyone resolves and reopens, live for the other person', (
    tester,
  ) async {
    final store = await _pumpBoth(tester, [sampleComment()]);
    for (final who in [kSam, kAna]) {
      await tester.openPanel(who: who, openHere: 1);
      await tester.openComment('Too small', who: who);
    }
    await tester.tapOn(kStrings.resolve, who: kAna);
    final [resolved] = store.comments;
    expect(resolved.resolvedBy?.id, kAna.id);
    expect(
      tester.within(find.textContaining('Resolved by Ana'), kSam),
      findsOneWidget,
    );

    await tester.tapOn(kStrings.reopen, who: kSam);
    expect(
      tester.within(find.text(kStrings.open), kAna),
      findsNWidgets(2),
      reason: "the comment's state, and a button of the sample page",
    );
    expect(tester.within(find.text(kStrings.resolve), kAna), findsOneWidget);
  });

  testWidgets('a resolve that fails says so and can be tried again', (
    tester,
  ) async {
    final harness = await _pumpOne(tester, comments: [sampleComment()]);
    await tester.openPanel(openHere: 1);
    await tester.openComment('Too small');
    harness.store.nextFailure.value = .refused;
    await tester.tapOn(kStrings.resolve);
    expect(find.text(kStrings.resolveFailed), findsOneWidget);
    await tester.tapOn(kStrings.retry);

    final [resolved] = harness.store.comments;
    expect(resolved.isResolved, isTrue);
    expect(find.text(kStrings.resolveFailed), findsNothing);
  });

  testWidgets("edit and delete are offered on a person's own words only", (
    tester,
  ) async {
    final reply = CommentReply(
      id: 'r1',
      author: kAna,
      body: 'How big?',
      createdAt: .utc(2026, 3, 5),
    );
    final harness = await _pumpOne(
      tester,
      comments: [
        sampleComment(id: 'mine', body: 'Mine', replies: [reply]),
        sampleComment(id: 'hers', body: 'Hers', author: kAna),
      ],
    );
    await tester.openPanel(openHere: 2);
    await tester.openComment('Hers');
    expect(find.text(kStrings.edit), findsNothing);
    expect(find.text(kStrings.delete), findsNothing);

    await tester.tapOn(kStrings.back);
    await tester.openComment('Mine');
    expect(find.text(kStrings.edit), findsOneWidget, reason: 'not the reply');
    expect(find.text(kStrings.delete), findsOneWidget);

    await tester.tapOn(kStrings.edit);
    await tester.enterText(tester.field().first, 'Mine, better');
    await tester.pumpAndSettle();
    harness.store.nextFailure.value = .refused;
    await tester.tapOn(kStrings.save);
    expect(find.text(kStrings.saveFailed), findsOneWidget);
    await tester.tapOn(kStrings.retry);
    expect(find.text('Mine, better'), findsOneWidget);
    expect(find.text(kStrings.edited), findsOneWidget);

    await tester.tapOn(kStrings.delete);
    expect(find.text(kStrings.deleteCommentQuestion), findsOneWidget);
    expect(harness.store.comments, hasLength(2), reason: 'it asks first');
    await tester.tapOn(kStrings.delete);

    expect(harness.store.comments.map((it) => it.id), ['hers']);
    expect(find.text('Hers'), findsOneWidget, reason: 'back at the list');
  });

  testWidgets('a person edits and deletes their own reply', (tester) async {
    final harness = await _pumpOne(
      tester,
      comments: [
        sampleComment(
          author: kAna,
          replies: [
            CommentReply(
              id: 'r1',
              author: kSam,
              body: 'Biger',
              createdAt: .utc(2026, 3, 5),
            ),
          ],
        ),
      ],
    );
    await tester.openPanel(openHere: 1);
    await tester.openComment('Too small');
    await tester.tapOn(kStrings.edit);
    await tester.enterText(tester.field().first, 'Bigger');
    await tester.pumpAndSettle();
    await tester.tapOn(kStrings.save);
    final [AppComment(replies: [reply])] = harness.store.comments;
    expect(reply.body, 'Bigger');

    await tester.tapOn(kStrings.delete);
    expect(find.text(kStrings.deleteReplyQuestion), findsOneWidget);
    await tester.tapOn(kStrings.delete);

    expect(harness.store.comments.expand((it) => it.replies), isEmpty);
    expect(harness.store.comments, hasLength(1));
  });

  testWidgets("a new nickname shows on that person's comments", (tester) async {
    await _pumpBoth(tester, [sampleComment()]);
    await tester.openPanel(who: kSam, openHere: 1);
    await tester.openPanel(who: kAna, openHere: 1);
    await tester.tapOn(kStrings.changeNickname, who: kSam);
    await tester.write('Sammy', who: kSam);
    await tester.tapOn(kStrings.save, who: kSam);

    for (final who in [kSam, kAna]) {
      expect(tester.within(find.text('Sammy'), who), findsOneWidget);
      expect(tester.within(find.text('Sam'), who), findsNothing);
    }
    expect(
      tester.within(find.text(kStrings.commentingAs('Sammy')), kSam),
      findsOneWidget,
    );
  });

  testWidgets('a text or nickname over the limit cannot be sent', (
    tester,
  ) async {
    final harness = await _pumpOne(tester);
    await tester.pick(find.text('Orders'));
    await tester.write('a' * (CommentLimits.body + 2));
    expect(find.text(kStrings.tooLong(2)), findsOneWidget);
    await tester.tapOn(kStrings.send);

    expect(harness.store.comments, isEmpty);
  });

  testWidgets('opening a comment outlines its element where it is now', (
    tester,
  ) async {
    _usePhone(tester, const Size(400, 800));
    await _pumpOne(
      tester,
      comments: [
        sampleComment(id: 'by-key'),
        sampleComment(
          id: 'by-label',
          body: 'By its label',
          elementKey: null,
          text: 'Best seller',
        ),
        sampleComment(id: 'gone', body: 'Its element is gone', elementKey: 'x'),
      ],
    );
    Rect outlined() => tester
        .widget<SelectionOutline>(find.byType(SelectionOutline))
        .selection
        .rect
        .deflate(SelectionOutline.air);
    await tester.openPanel(openHere: 3);
    await tester.openComment('Too small');
    expect(outlined(), tester.getRect(find.text('Orders')));
    expect(find.text(kStrings.placeOutlined), findsOneWidget);

    await tester.tapOn(kStrings.back);
    await tester.openComment('By its label');
    expect(outlined(), tester.getRect(find.text('Best seller')));

    await tester.tapOn(kStrings.back);
    await tester.openComment('Its element is gone');
    expect(find.byType(SelectionOutline), findsNothing);
    expect(find.text(kStrings.placeNotVisible), findsOneWidget);
  });

  testWidgets('what was picked is what is outlined later', (tester) async {
    _usePhone(tester, const Size(400, 800));
    await _pumpOne(
      tester,
      home: Scaffold(
        body: Column(
          children: [
            const SizedBox(height: 40),
            for (final name in const ['One', 'Two', 'Three']) Text(name),
          ],
        ),
      ),
    );
    Rect? outlined() => tester
        .widgetList<SelectionOutline>(find.byType(SelectionOutline))
        .singleOrNull
        ?.selection
        .rect
        .deflate(SelectionOutline.air);
    await tester.pick(find.text('Two'));
    await tester.write('The second row');
    await tester.tapOn(kStrings.send);
    await tester.tapOn(kStrings.addComment);
    await tester.tapOn(kStrings.area);
    await tester.dragFrom(const Offset(40, 100), const Offset(100, 60));
    await tester.pumpAndSettle();
    await tester.write('An area');
    await tester.tapOn(kStrings.send);
    await tester.tapOn(kStrings.addComment);
    await tester.tapOn(kStrings.screen);
    await tester.write('All of it');
    await tester.tapOn(kStrings.send);

    await tester.openPanel(openHere: 3);
    final places = <Rect?>[];
    for (final body in ['The second row', 'An area', 'All of it']) {
      await tester.openComment(body);
      places.add(outlined());
      await tester.tapOn(kStrings.back);
    }

    expect(places, [
      tester.getRect(find.text('Two')),
      const Rect.fromLTRB(40, 100, 140, 160),
      Offset.zero & const Size(400, 800),
    ]);
  });

  testWidgets(
    'the outline follows a scroll, and goes when it is out of sight',
    (tester) async {
      _usePhone(tester, const Size(400, 800));
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await _pumpOne(
        tester,
        home: Scaffold(
          body: ListView(
            controller: scroll,
            children: const [
              SizedBox(height: 200),
              Text('Orders', key: ValueKey('title')),
              SizedBox(height: 2000),
            ],
          ),
        ),
        comments: [sampleComment()],
      );
      await tester.openPanel(openHere: 1);
      await tester.openComment('Too small');
      scroll.jumpTo(50);
      await tester.pumpAndSettle();
      final outline = tester.widget<SelectionOutline>(
        find.byType(SelectionOutline),
      );
      expect(
        outline.selection.rect.deflate(SelectionOutline.air),
        tester.getRect(find.text('Orders')),
      );
      scroll.jumpTo(900);
      await tester.pumpAndSettle();
      expect(find.text(kStrings.placeNotVisible), findsOneWidget);
      scroll.jumpTo(0);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.text(kStrings.placeOutlined), findsOneWidget);
    },
  );

  testWidgets('a long press in a field offers the text menu', (tester) async {
    await _pumpOne(tester);
    await tester.pick(find.text('Orders'));
    await tester.write('Bigger');
    await tester.longPressAt(
      tester.getTopLeft(tester.field()) + const Offset(10, 10),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cut'));
    await tester.pumpAndSettle();

    expect(find.text('Bigger'), findsNothing);
  });

  testWidgets('a place on another screen is named, and found once there', (
    tester,
  ) async {
    final harness = await _pumpOne(
      tester,
      comments: [sampleComment(screen: '/profile')],
    );
    await tester.openPanel();
    await tester.tapOn(kStrings.allScreens);
    await tester.openComment('Too small');
    expect(find.text(kStrings.placeElsewhere('/profile')), findsOneWidget);

    harness.screen.value = '/profile';
    tester.binding.scheduleFrame();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text(kStrings.placeOutlined), findsOneWidget);
  });

  testWidgets('a place under a sheet is not outlined through it', (
    tester,
  ) async {
    _usePhone(tester, const Size(400, 800));
    await _pumpOne(
      tester,
      comments: [sampleComment(elementName: 'SaveButton', elementKey: 'save')],
    );

    showDialog<void>(
      context: tester.element(find.byType(OrdersPage)),
      builder: (_) => const Dialog.fullscreen(child: Text('On top')),
    );
    await tester.pumpAndSettle();
    await tester.openPanel(openHere: 1);
    await tester.openComment('Too small');
    expect(find.text(kStrings.placeNotVisible), findsOneWidget);
    await tester.write('Works over a dialog');
    await tester.tapOn(kStrings.send);

    expect(find.text('Works over a dialog'), findsOneWidget);
  });

  testWidgets('the card stands clear of the element it is about', (
    tester,
  ) async {
    _usePhone(tester, const Size(400, 420));
    await _pumpOne(
      tester,
      comments: [
        sampleComment(id: 'top', body: 'At the top'),
        sampleComment(
          id: 'low',
          body: 'Low down',
          elementName: 'Card',
          elementKey: 'ornament',
        ),
      ],
    );
    await tester.openPanel(openHere: 2);
    double cardTop() => tester
        .getTopLeft(
          find.descendant(
            of: find.byType(DockedCard),
            matching: find.byType(ClipRRect),
          ),
        )
        .dy;
    await tester.openComment('At the top');
    final besideTop = cardTop();
    await tester.tapOn(kStrings.back);
    await tester.tapOn(kStrings.close);
    await tester.openPanel(openHere: 2);
    await tester.scrollUntilVisible(
      find.text('Low down'),
      60,
      scrollable: find.descendant(
        of: find.byType(DockedCard),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.openComment('Low down');

    expect(besideTop, greaterThan(100));
    expect(cardTop(), lessThan(20));
  });

  testWidgets('loading, a failed load and a stopped stream each say so', (
    tester,
  ) async {
    final streams = <StreamController<List<AppComment>>>[];
    final harness = CommentsHarness()..backend = ManualBackend(streams);
    await tester.pumpWidget(harness.app());
    await tester.openPanel();
    final loadings = [find.text(kStrings.loading).evaluate().length];

    streams.removeLast().addError(StateError('No connection'));
    await tester.pumpAndSettle();
    expect(find.text(kStrings.loadFailed), findsOneWidget);
    loadings.add(find.text(kStrings.loading).evaluate().length);

    await tester.tapOn(kStrings.retry);
    loadings.add(find.text(kStrings.loading).evaluate().length);
    expect(loadings, [1, 0, 1]);
    final afterRetry = streams.removeLast()..add([sampleComment()]);
    await tester.pumpAndSettle();
    expect(find.text('Too small'), findsOneWidget);

    unawaited(afterRetry.close());
    await tester.pumpAndSettle();
    expect(find.text(kStrings.updatesStopped), findsOneWidget);
    expect(find.text('Too small'), findsOneWidget, reason: 'still readable');
  });

  testWidgets('one subscription at a time, and none left behind', (
    tester,
  ) async {
    final harness = await _pumpOne(tester);
    final (first, other) = (harness.store, sharedComments());
    final counts = <(int, int)>[];
    void count() => counts.add((first.listenerCount, other.listenerCount));
    await tester.pumpWidget(harness.app());
    await tester.openPanel();
    count();
    harness.backend = other.backendOf(kSam.id);
    await tester.pumpWidget(harness.app());
    count();
    await tester.pumpWidget(harness.app(isSignedIn: false));
    count();
    await tester.pumpWidget(harness.app(signedIn: kAna));
    count();
    await tester.pumpWidget(harness.app(isEnabled: false));
    count();
    await tester.pumpWidget(harness.app());
    await tester.pumpWidget(const SizedBox());
    count();

    expect(counts, [(1, 0), (0, 1), (0, 0), (0, 1), (0, 0), (0, 0)]);
  });

  testWidgets('a new backend keeps what is being written', (tester) async {
    final harness = await _pumpOne(tester);
    await tester.pick(find.text('Orders'));
    await tester.write('Bigger');
    final other = sharedComments();
    harness.backend = other.backendOf(kSam.id);
    await tester.pumpWidget(harness.app());
    await tester.tapOn(kStrings.send);

    final [sent] = other.comments;
    expect(sent.body, 'Bigger');
  });

  testWidgets('signing out closes everything', (tester) async {
    final harness = await _pumpOne(tester, comments: [sampleComment()]);
    await tester.openPanel(openHere: 1);
    final shown = <int>[];
    for (final next in [
      harness.app(isSignedIn: false),
      harness.app(signedIn: kAna),
    ]) {
      await tester.pumpWidget(next);
      await tester.pumpAndSettle();
      shown.add(find.text('Too small').evaluate().length);
    }

    expect(shown, [0, 0]);
  });

  testWidgets('a reply survives its comment being deleted by its author', (
    tester,
  ) async {
    await _pumpBoth(tester, [sampleComment()]);
    for (final who in [kSam, kAna]) {
      await tester.openPanel(who: who, openHere: 1);
      await tester.openComment('Too small', who: who);
    }
    await tester.write('A long answer', who: kAna);
    await tester.tapOn(kStrings.delete, who: kSam);
    await tester.tapOn(kStrings.delete, who: kSam);

    expect(
      tester.within(find.text(kStrings.commentDeleted), kAna),
      findsOneWidget,
    );
    expect(tester.within(find.text('A long answer'), kAna), findsOneWidget);
  });

  testWidgets('the app stays usable beside the panel', (tester) async {
    final harness = await _pumpOne(tester);
    await tester.openPanel();
    await tester.tapAt(
      tester.getTopLeft(find.byType(SaveButton)) + const Offset(8, 8),
    );
    await tester.pumpAndSettle();

    expect(harness.saves, 1);
    expect(find.text(kStrings.comments), findsOneWidget);
  });

  testWidgets('Escape goes back one step at a time', (tester) async {
    await _pumpOne(tester, comments: [sampleComment()]);
    await tester.openPanel(openHere: 1);
    await tester.openComment('Too small');
    await tester.sendKeyEvent(.escape);
    await tester.pumpAndSettle();
    expect(find.text(kStrings.comments), findsOneWidget);
    await tester.sendKeyEvent(.escape);
    await tester.pumpAndSettle();

    expect(find.text(kStrings.comments), findsNothing);
  });

  testWidgets('Escape goes back while a reply is being written', (
    tester,
  ) async {
    await _pumpOne(tester, comments: [sampleComment()]);
    await tester.openPanel(openHere: 1);
    await tester.openComment('Too small');
    await tester.write('Bigger');
    await tester.sendKeyEvent(.escape);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(find.text(kStrings.comments), findsOneWidget);
  });

  testWidgets('a comment is plain text', (tester) async {
    const body = '<b>Bold</b> [link](https://example.com)';
    await _pumpOne(tester, comments: [sampleComment(body: body)]);
    await tester.openPanel(openHere: 1);

    expect(tester.widget<Text>(find.text(body)).data, body);
  });

  for (final (name, size, keyboard) in [
    ('a small phone', const Size(320, 568), 0.0),
    ('a small phone with its keyboard', const Size(320, 568), 253.0),
    ('a landscape phone', const Size(667, 375), 0.0),
    ('a landscape phone with its keyboard', const Size(667, 375), 162.0),
    ('a tablet', const Size(1024, 1366), 0.0),
  ]) {
    testWidgets('everything fits $name with the largest text', (tester) async {
      _usePhone(tester, size);
      tester.platformDispatcher.textScaleFactorTestValue = 3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final screen = Offset.zero & Size(size.width, size.height - keyboard);
      void useKeyboard() =>
          tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      final harness = await _pumpOne(
        tester,
        home: const Scaffold(),
        comments: [
          sampleComment(
            body: 'A long comment that wraps over several lines. ' * 4,
            replies: [
              for (var index = 0; index < 4; index++)
                CommentReply(
                  id: 'r$index',
                  author: index.isEven ? kSam : kAna,
                  body: 'An answer of a few words, number $index',
                  createdAt: .utc(2026, 3, 5, index),
                ),
            ],
          ),
        ],
      );
      Future<void> expectInside(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        final rect = tester.getRect(target);
        expect(screen.contains(rect.center), isTrue, reason: '$target $rect');
      }

      await tester.tapOn(kStrings.addComment);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      useKeyboard();
      await tester.pumpAndSettle();
      harness.store.nextFailure.value = .refused;
      await tester.write('Bigger');
      await tester.tapOn(kStrings.send);
      await expectInside(find.text(kStrings.retry));
      await tester.tapOn(kStrings.retry);

      await tester.openPanel(
        openHere: harness.store.comments.where((it) => !it.isResolved).length,
      );
      final row = find.textContaining('A long comment');
      await tester.scrollUntilVisible(
        row,
        80,
        scrollable: find.descendant(
          of: find.byType(DockedCard),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.openComment('A long comment');
      await tester.write('One more');
      await tester.tapOn(kStrings.send);
      await expectInside(find.text('One more'));
      await expectInside(tester.field());
    });
  }

  testWidgets('every control of the panel is named and big enough', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    _usePhone(tester, const Size(400, 1400));
    await _pumpOne(tester, comments: [sampleComment()]);
    void check(List<String> labels) {
      for (final label in labels) {
        final node = tester.getSemantics(find.bySemanticsLabel(label).first);
        expect(node.flagsCollection.isButton, isTrue, reason: label);
        expect(node.rect.shortestSide, greaterThanOrEqualTo(44), reason: label);
      }
    }

    check([kStrings.addComment, kStrings.showComments(1)]);
    await tester.openPanel(openHere: 1);
    check([
      kStrings.addComment,
      kStrings.close,
      kStrings.changeNickname,
      kStrings.thisScreen,
      kStrings.allScreens,
      kStrings.resolved,
    ]);
    await tester.openComment('Too small');
    check([
      kStrings.back,
      kStrings.resolve,
      kStrings.edit,
      kStrings.delete,
      kStrings.send,
    ]);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

  testWidgets('with reduced motion nothing moves', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pumpOne(tester);
    await tester.tap(find.bySemanticsLabel(kStrings.showComments(0)));
    await tester.pump();
    await tester.pump();

    expect(tester.binding.transientCallbackCount, 0);
  });
}
