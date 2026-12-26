import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';

/// What the person is pointing at, and its name when it has one.
typedef Selection = ({Rect rect, String? name});

/// Outlines the selection and, when asked, dims the rest of the screen.
class SelectionOutline extends StatelessWidget {
  const new({
    required this.selection,
    required this.colors,
    this.isDimmed = true,
    super.key,
  });

  /// Keeps the outline off an element's own edge.
  static const air = 4.0;

  static const _nameHeight = 28.0;
  static const _gap = 6.0;

  final Selection selection;
  final CommentsColors colors;
  final bool isDimmed;

  /// What the outline and its name take, on a screen that is free from [top].
  static Rect spaceOf(Selection selection, {required double top}) {
    final (:rect, :name) = selection;
    if (name == null) return rect;

    return _isNameAbove(rect, top: top)
        ? .fromLTRB(rect.left, _nameAbove(rect), rect.right, rect.bottom)
        : .fromLTRB(
            rect.left,
            rect.top,
            rect.right,
            rect.bottom + _gap + _nameHeight,
          );
  }

  static double _nameAbove(Rect rect) => rect.top - _nameHeight - _gap;

  static bool _isNameAbove(Rect rect, {required double top}) =>
      _nameAbove(rect) >= top;

  @override
  Widget build(BuildContext context) {
    final (:rect, :name) = selection;
    final top = MediaQuery.paddingOf(context).top;

    return Stack(
      fit: .expand,
      children: [
        CustomPaint(
          painter: _OutlinePainter(
            rect: rect,
            colors: colors,
            isDimmed: isDimmed,
          ),
        ),
        if (name != null)
          CustomSingleChildLayout(
            delegate: _NamePlace(
              left: rect.left,
              top: _isNameAbove(rect, top: top)
                  ? _nameAbove(rect)
                  : rect.bottom + _gap,
            ),
            child: _Name(name: name, colors: colors),
          ),
      ],
    );
  }
}

/// Keeps the name on screen, wherever the element is.
class _NamePlace extends SingleChildLayoutDelegate {
  const new({required this.left, required this.top});

  static const _margin = 4.0;

  final double left;
  final double top;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.deflate(const .all(_margin)).loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => .new(
    _within(left, size.width - childSize.width),
    _within(top, size.height - childSize.height),
  );

  double _within(double wanted, double room) =>
      wanted.clamp(_margin, room < _margin * 2 ? _margin : room - _margin);

  @override
  bool shouldRelayout(_NamePlace oldDelegate) =>
      left != oldDelegate.left || top != oldDelegate.top;
}

class _Name extends StatelessWidget {
  const new({required this.name, required this.colors});

  final String name;
  final CommentsColors colors;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: colors.accent, borderRadius: .circular(6)),
    child: Padding(
      padding: const .symmetric(horizontal: 8, vertical: 4),
      child: Text(
        name,
        maxLines: 1,
        overflow: .ellipsis,
        textScaler: .noScaling,
        style: CommentsLook.text(color: colors.accentInk),
      ),
    ),
  );
}

class _OutlinePainter extends CustomPainter {
  const new({required this.rect, required this.colors, required this.isDimmed});

  static const _dim = Color(0x40000000);
  static const _corner = Radius.circular(4);

  final Rect rect;
  final CommentsColors colors;
  final bool isDimmed;

  @override
  void paint(Canvas canvas, Size size) {
    // Kept a little inside the screen, or a full-width element shows no sides.
    final edge = rect.intersect((Offset.zero & size).deflate(2));
    if (edge.isEmpty) return;
    final shape = RRect.fromRectAndRadius(edge, _corner);
    if (isDimmed) {
      canvas.drawDRRect(
        RRect.fromRectAndRadius(Offset.zero & size, .zero),
        shape,
        Paint()..color = _dim,
      );
    }
    canvas
      // The surface under the accent keeps the line visible on any color.
      ..drawRRect(
        shape,
        Paint()
          ..style = .stroke
          ..strokeWidth = 5
          ..color = colors.surface,
      )
      ..drawRRect(
        shape,
        Paint()
          ..style = .stroke
          ..strokeWidth = 2.5
          ..color = colors.accent,
      );
  }

  @override
  bool shouldRepaint(_OutlinePainter oldDelegate) =>
      rect != oldDelegate.rect ||
      colors != oldDelegate.colors ||
      isDimmed != oldDelegate.isDimmed;
}
