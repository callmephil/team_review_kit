import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_review_kit/team_review_kit.dart';

const _kSam = CommentPerson(id: 'p1', nickname: 'Sam');

void main() {
  test('an anchor survives a trip through JSON', () {
    const anchor = CommentAnchor(
      kind: .element,
      screen: '/orders',
      elementName: 'SaveButton',
      elementKey: 'save',
      ancestors: ['OrdersPage', 'Card'],
      text: 'Save',
      rect: Rect.fromLTWH(16, 40.5, 120, 48),
      screenSize: Size(390, 844),
      codeFile: 'lib/orders_page.dart',
      codeLine: 42,
      codeColumn: 13,
    );
    final sent = jsonEncode(anchor.toJson());
    final read = CommentAnchor.fromJson(
      jsonDecode(sent) as Map<String, dynamic>,
    );

    expect(jsonEncode(read.toJson()), sent);
    expect(read.rect, anchor.rect);
    expect(read.screenSize, anchor.screenSize);
    expect(read.kind, anchor.kind);
  });

  test('an anchor without its place is refused', () {
    expect(
      () => CommentAnchor.fromJson(const {'kind': 'area'}),
      throwsFormatException,
    );
  });

  test('an anchor with nothing known but its place reads back as nulls', () {
    final anchor = CommentAnchor.fromJson(const {
      'kind': 'area',
      'rect': {'left': 1, 'top': 2, 'width': 3, 'height': 4},
      'screenSize': {'width': 390, 'height': 844},
    });

    expect(anchor.rect, const Rect.fromLTWH(1, 2, 3, 4));
    expect(anchor.ancestors, isEmpty);
    expect(
      (anchor.screen, anchor.elementName, anchor.codeFile, anchor.codeLine),
      (null, null, null, null),
    );
  });

  test('new comments and replies carry an id of their own', () {
    const anchor = CommentAnchor(kind: .screen, rect: .zero, screenSize: .zero);
    final ids = {
      for (var i = 0; i < 50; i++) ...[
        AppComment.create(author: _kSam, body: 'Hi', anchor: anchor).id,
        CommentReply.create(author: _kSam, body: 'Yes').id,
      ],
    };

    expect(ids, hasLength(100));
    expect(
      ids,
      everyElement(
        matches(
          RegExp(
            '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}'
            r'-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      ),
    );
  });

  test('a comment is resolved once it has a time for it', () {
    AppComment resolvedAt(DateTime? time) => .new(
      id: '1',
      author: _kSam,
      body: 'Hi',
      createdAt: DateTime.utc(2026),
      anchor: const CommentAnchor(
        kind: .screen,
        rect: .zero,
        screenSize: .zero,
      ),
      resolvedAt: time,
    );

    expect(resolvedAt(null).isResolved, isFalse);
    expect(resolvedAt(DateTime.utc(2026)).isResolved, isTrue);
  });
}
