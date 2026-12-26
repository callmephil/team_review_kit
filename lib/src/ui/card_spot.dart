import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/place_sight.dart';
import 'package:team_review_kit/src/ui/selection_outline.dart';

/// Where a card stands and how large it may be. The place it is about stays in
/// sight whenever there is room.
@immutable
final class CardSpot {
  const new _({
    required this.taken,
    required this.alignment,
    required this.size,
    required this._bounds,
    required this._keyboardTop,
  });

  /// Stands clear of [selection], its outline and its name. When neither side
  /// leaves room for a usable card, it takes its usual size and covers it.
  factory of(BuildContext context, {Selection? selection}) {
    final screen = MediaQuery.sizeOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context);
    final taken =
        MediaQuery.paddingOf(context) +
        keyboard +
        const .all(CommentsLook.margin);
    final free = Size(
      max(0, screen.width - taken.horizontal),
      max(0, screen.height - taken.vertical),
    );
    final isWide = screen.width >= _wide;
    final usual = Size(
      isWide ? min(free.width, _width) : free.width,
      min(free.height, isWide ? _tallest : screen.height * _share),
    );
    CardSpot spot(Alignment alignment, Size size) => ._(
      taken: taken,
      alignment: alignment,
      size: size,
      bounds: alignment.inscribe(size, taken.topLeft & free),
      keyboardTop: screen.height - keyboard.bottom,
    );
    if (selection == null) {
      return spot(isWide ? .bottomRight : .bottomCenter, usual);
    }

    final room = taken.topLeft & free;
    final kept = SelectionOutline.spaceOf(
      selection,
      top: MediaQuery.paddingOf(context).top,
    ).inflate(CommentsLook.gap);
    final (left, right) = (kept.left - room.left, room.right - kept.right);
    final (above, below) = (kept.top - room.top, room.bottom - kept.bottom);
    final besides = max(left, right);
    if (isWide && besides >= _narrowest) {
      return spot(
        left > right ? .bottomLeft : .bottomRight,
        .new(min(usual.width, besides), usual.height),
      );
    }
    final tallest = max(above, below);
    final alignment = switch ((isWide, above > below)) {
      (true, true) => Alignment.topRight,
      (true, false) => Alignment.bottomRight,
      (false, true) => Alignment.topCenter,
      (false, false) => Alignment.bottomCenter,
    };
    final text = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: CommentsLook.largestText);
    final hasRoom = tallest >= _shortest * text.scale(1);

    return spot(
      alignment,
      hasRoom ? .new(usual.width, min(usual.height, tallest)) : usual,
    );
  }

  static const _wide = 600.0;
  static const _width = 400.0;
  static const _narrowest = 280.0;
  static const _tallest = 720.0;
  static const _share = 0.6;

  /// Holds the header, the box to write in and some of the conversation.
  static const _shortest = 200.0;

  /// The edges no card stands on: the notch, the keyboard and a margin.
  final EdgeInsets taken;
  final Alignment alignment;

  /// The most the card takes.
  final Size size;

  final Rect _bounds;
  final double _keyboardTop;

  /// Covered means the card, at its full size, or the keyboard is over any part
  /// of [place].
  PlaceSight sightOf(Rect? place) => switch (place) {
    null => .missing,
    _ when _bounds.overlaps(place) || place.bottom > _keyboardTop => .covered,
    _ => .clear,
  };
}
