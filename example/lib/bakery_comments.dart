import 'package:flutter/widgets.dart';
import 'package:team_review_kit/team_review_kit.dart';
import 'package:team_review_kit/testing.dart';

/// Two made-up people and what they said about the bakery.
abstract final class BakeryComments {
  static const sam = CommentPerson(id: 'sam', nickname: 'Sam');
  static const ana = CommentPerson(id: 'ana', nickname: 'Ana');
  static const List<CommentPerson> people = [sam, ana];

  static MemoryComments sample() {
    final now = DateTime.timestamp();
    DateTime ago(int minutes) => now.subtract(Duration(minutes: minutes));

    return .new(
      people: people,
      delay: const Duration(milliseconds: 600),
      comments: [
        AppComment(
          id: 'rye',
          author: ana,
          body:
              'The rye always sells out by nine. Can this row say how many '
              'are left?',
          createdAt: ago(48),
          anchor: _cardOf('Rye with seeds'),
          appVersion: '1.4.0 (12)',
          device: 'iPhone 17',
          replies: [
            CommentReply(
              id: 'rye-1',
              author: sam,
              body: 'Yes. A number, or only “almost gone”?',
              createdAt: ago(31),
            ),
            CommentReply(
              id: 'rye-2',
              author: ana,
              body: '“Almost gone” is enough, from five loaves down.',
              createdAt: ago(27),
              updatedAt: ago(26),
            ),
          ],
        ),
        AppComment(
          id: 'pickup',
          author: sam,
          body: 'Offer 6:30 as well. People ask for it before work.',
          createdAt: ago(20),
          updatedAt: ago(12),
          anchor: const CommentAnchor(
            kind: .screen,
            screen: '/pickup',
            rect: .fromLTWH(0, 0, 402, 874),
            screenSize: Size(402, 874),
          ),
        ),
        AppComment(
          id: 'ciabatta',
          author: ana,
          body: 'The price was cut off on small phones.',
          createdAt: ago(190),
          anchor: _cardOf('Olive ciabatta'),
          resolvedAt: ago(65),
          resolvedBy: sam,
        ),
        AppComment(
          id: 'title',
          author: sam,
          body: 'Say which day this is for.',
          createdAt: ago(240),
          anchor: const CommentAnchor(
            kind: .element,
            screen: '/order',
            elementName: 'Text',
            text: 'Order for tomorrow',
            rect: .fromLTWH(118, 80, 166, 28),
            screenSize: Size(402, 874),
          ),
          resolvedAt: ago(90),
          resolvedBy: ana,
        ),
      ],
    );
  }

  static CommentAnchor _cardOf(String bread) => .new(
    kind: .element,
    screen: '/order',
    elementName: 'BreadCard',
    elementKey: bread,
    ancestors: const ['OrderPage'],
    text: bread,
    rect: const Rect.fromLTWH(20, 214, 362, 68),
    screenSize: const Size(402, 874),
  );
}
