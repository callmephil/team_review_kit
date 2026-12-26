import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_review_kit/src/ui/comments_field.dart';
import 'package:team_review_kit/team_review_kit.dart';
import 'package:team_review_kit/testing.dart';

import 'orders_page.dart';

const kSam = CommentPerson(id: 'p1', nickname: 'Sam');
const kAna = CommentPerson(id: 'p2', nickname: 'Ana');
const kStrings = CommentsStrings();

MemoryComments sharedComments([List<AppComment> comments = const []]) =>
    .new(people: const [kSam, kAna], comments: comments);

/// A comment on the sample page's title, unless told otherwise.
AppComment sampleComment({
  String id = 'c1',
  CommentPerson author = kSam,
  String body = 'Too small',
  String? screen = '/orders',
  String elementName = 'Text',
  String? elementKey = 'title',
  String? text = 'Orders',
  DateTime? createdAt,
  DateTime? updatedAt,
  DateTime? resolvedAt,
  CommentPerson? resolvedBy,
  String? appVersion,
  List<CommentReply> replies = const [],
}) => .new(
  id: id,
  author: author,
  body: body,
  createdAt: createdAt ?? DateTime.utc(2026, 3, 4, 12),
  updatedAt: updatedAt,
  resolvedAt: resolvedAt,
  resolvedBy: resolvedBy,
  appVersion: appVersion,
  replies: replies,
  anchor: CommentAnchor(
    kind: .element,
    screen: screen,
    elementName: elementName,
    elementKey: elementKey,
    text: text,
    rect: const Rect.fromLTWH(0, 60, 80, 20),
    screenSize: const Size(800, 600),
  ),
);

/// The sample page under the tool, with what was picked on it.
class CommentsHarness {
  new({MemoryComments? store, this.person = kSam})
    : store = store ?? sharedComments();

  final MemoryComments store;
  final CommentPerson person;
  final ValueNotifier<String> screen = ValueNotifier('/orders');
  final picked = <CommentAnchor>[];
  late CommentsBackend backend = store.backendOf(person.id);
  int saves = 0;

  Widget app({
    bool isSignedIn = true,
    bool isEnabled = true,
    CommentPerson? signedIn,
    CommentsStrings strings = kStrings,
    Widget? home,
  }) => MaterialApp(
    builder: (context, child) => CommentsOverlay(
      person: isSignedIn ? (signedIn ?? person) : null,
      backend: backend,
      currentScreen: () => screen.value,
      isEnabled: isEnabled,
      onPicked: picked.add,
      appVersion: '2.1.0 (7)',
      device: 'Pixel 9',
      strings: strings,
      child: child!,
    ),
    home: home ?? OrdersPage(onSaved: () => saves++),
  );
}

/// What a person does with the tool, by the words they see. Given a person,
/// only inside their half of the screen.
extension CommentsHands on WidgetTester {
  Finder within(Finder finder, CommentPerson? who) => who == null
      ? finder
      : find.descendant(
          of: find.byKey(ValueKey(who.id)),
          matching: finder,
          skipOffstage: false,
        );

  Future<void> tapOn(String label, {CommentPerson? who}) async {
    final target = within(find.bySemanticsLabel(label), who).last;
    await ensureVisible(target);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }

  Finder field({CommentPerson? who}) => within(
    find.descendant(
      of: find.byType(CommentsField),
      matching: find.byType(EditableText),
    ),
    who,
  );

  Future<void> write(String text, {CommentPerson? who}) async {
    await enterText(field(who: who).last, text);
    await pumpAndSettle();
  }

  Future<void> openPanel({CommentPerson? who, int openHere = 0}) =>
      tapOn(kStrings.showComments(openHere), who: who);

  Future<void> openComment(String body, {CommentPerson? who}) async {
    final row = within(find.textContaining(body), who).last;
    await ensureVisible(row);
    await pumpAndSettle();
    // Its middle can be out of sight when the text is large.
    await tapAt(getTopLeft(row) + const Offset(8, 8));
    await pumpAndSettle();
  }

  Future<void> pick(Finder element, {CommentPerson? who}) async {
    await tapOn(kStrings.addComment, who: who);
    await tapAt(getCenter(within(element, who)));
    await pumpAndSettle();
  }
}

/// Two phones side by side over the same comments.
class TwoPhones extends StatelessWidget {
  const new({required this.first, required this.second, super.key});

  static const screen = Size(400, 860);

  final CommentsHarness first;
  final CommentsHarness second;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: .ltr,
    child: Row(
      children: [
        for (final phone in [first, second])
          SizedBox.fromSize(
            key: ValueKey(phone.person.id),
            size: screen,
            // Each app's page hides what is painted before it from a screen
            // reader, up to the nearest container.
            child: Semantics(
              container: true,
              child: MediaQuery(
                data: const MediaQueryData(size: screen),
                child: phone.app(),
              ),
            ),
          ),
      ],
    ),
  );
}
