import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:team_review_kit/team_review_kit.dart';
import 'package:team_review_kit/testing.dart';
import 'package:team_review_kit_example/bakery_comments.dart';
import 'package:team_review_kit_example/main.dart';
import 'package:team_review_kit_example/order_button.dart';

const _kStrings = CommentsStrings();

/// Not by its semantics, which a phone leaves off until asked.
Finder _control(String label) => find.byWidgetPredicate(
  (it) => it is Semantics && it.properties.label == label,
);

/// Takes one comment through everything on a real phone or simulator.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pick, send, fail, retry, reply, resolve, delete', (
    tester,
  ) async {
    final store = MemoryComments(people: BakeryComments.people);
    await tester.pumpWidget(ExampleApp(store: store));
    await tester.pumpAndSettle();
    Future<void> tapOn(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    final field = find.byType(EditableText).last;
    await tapOn(_control(_kStrings.addComment));
    await tester.tapAt(
      tester.getRect(find.byType(OrderButton)).centerLeft + const Offset(24, 0),
    );
    await tester.pumpAndSettle();
    await tester.enterText(field, 'Say how many loaves are left');
    await tester.pumpAndSettle();
    store.nextFailure.value = .answerLost;
    await tapOn(find.text(_kStrings.send));
    expect(find.text(_kStrings.sendFailed), findsOneWidget);
    await tapOn(find.text(_kStrings.retry));
    final sent = store.comments.single;
    expect(sent.anchor.elementName, 'OrderButton');

    await tapOn(_control(_kStrings.showComments(1)));
    await tapOn(find.text('Say how many loaves are left'));
    expect(find.text(_kStrings.placeOutlined), findsOneWidget);
    await store
        .backendOf(BakeryComments.ana.id)
        .reply(
          commentId: sent.id,
          reply: .create(author: BakeryComments.ana, body: 'Only when few?'),
        );
    await tester.pumpAndSettle();
    expect(find.text('Only when few?'), findsOneWidget);
    await tester.enterText(field, 'Yes, under five');
    await tester.pumpAndSettle();
    await tapOn(find.text(_kStrings.send));
    expect(store.comments.single.replies, hasLength(2));

    await tapOn(find.text(_kStrings.resolve));
    expect(store.comments.single.resolvedBy?.id, BakeryComments.sam.id);

    await tapOn(find.text(_kStrings.delete).first);
    await tapOn(find.text(_kStrings.delete).first);
    expect(store.comments, isEmpty);
    expect(find.text(_kStrings.noneOpenHere), findsOneWidget);
  });
}
