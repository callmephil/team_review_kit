import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';
import 'package:team_review_kit/src/ui/comments_glyph.dart';
import 'package:team_review_kit/src/ui/comments_glyph_button.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_strings.dart';
import 'package:team_review_kit/src/ui/comments_tap.dart';

/// Two controls in one pill: start a comment, and show the comments with how
/// many are open here. It can be dragged out of the way.
class CommentButton extends StatelessWidget {
  const new({
    required this.strings,
    required this.colors,
    required this.openHere,
    required this.hasFailed,
    required this.onAdd,
    required this.onOpen,
    super.key,
  });

  static const _size = Size(CommentsLook.target, CommentsLook.target * 2);

  static const _mostShown = 99;

  final CommentsStrings strings;
  final CommentsColors colors;
  final int openHere;
  final bool hasFailed;
  final VoidCallback onAdd;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => _Draggable(
    size: _size,
    child: DecoratedBox(
      decoration: colors.raised(_size.width / 2),
      child: SizedBox.fromSize(
        size: _size,
        child: Column(
          children: [
            CommentsGlyphButton(
              shape: .plus,
              label: strings.addComment,
              colors: colors,
              color: colors.accent,
              onPressed: onAdd,
            ),
            CommentsTap(
              colors: colors,
              label: hasFailed
                  ? strings.showFailedComments
                  : strings.showComments(openHere),
              onPressed: onOpen,
              child: _CountGlyph(
                colors: colors,
                count: switch (openHere) {
                  _ when hasFailed => '!',
                  0 => '',
                  > _mostShown => '$_mostShown+',
                  final count => '$count',
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Lets a finger move [child] anywhere in the room the screen leaves free.
class _Draggable extends StatefulWidget {
  const new({required this.size, required this.child});

  final Size size;
  final Widget child;

  @override
  State<_Draggable> createState() => _DraggableState();
}

class _DraggableState extends State<_Draggable> {
  /// As a share of the free room, so it stays on screen when that changes.
  var _place = const Offset(1, 0.7);

  void _drag(Offset by, Size room) => setState(() {
    _place = Offset(
      _moved(_place.dx, by.dx, room.width),
      _moved(_place.dy, by.dy, room.height),
    );
  });

  double _moved(double share, double by, double room) =>
      room <= 0 ? share : (share + by / room).clamp(0, 1);

  @override
  Widget build(BuildContext context) {
    final taken =
        MediaQuery.paddingOf(context) +
        MediaQuery.viewInsetsOf(context) +
        const EdgeInsets.all(CommentsLook.margin);

    return LayoutBuilder(
      builder: (context, constraints) {
        final free = taken.deflateSize(constraints.biggest);
        final room = Size(
          (free.width - widget.size.width).clamp(0, double.infinity),
          (free.height - widget.size.height).clamp(0, double.infinity),
        );

        return Stack(
          alignment: .topLeft,
          children: [
            Positioned(
              left: taken.left + room.width * _place.dx,
              top: taken.top + room.height * _place.dy,
              child: GestureDetector(
                onPanUpdate: (details) => _drag(details.delta, room),
                child: widget.child,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CountGlyph extends StatelessWidget {
  const new({required this.colors, required this.count});

  static const _glyph = 32.0;

  final CommentsColors colors;
  final String count;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: CommentsLook.target,
    child: Stack(
      alignment: .center,
      children: [
        CommentsGlyph(shape: .bubble, color: colors.accent, size: _glyph),
        Positioned(
          top: 11,
          child: Text(
            count,
            textScaler: .noScaling,
            style: CommentsLook.text(
              color: colors.ink,
              weight: .w700,
              size: CommentsLook.small,
            ),
          ),
        ),
      ],
    ),
  );
}
