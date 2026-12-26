import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/comment_anchor.dart';
import 'package:team_review_kit/src/ui/card_spot.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';
import 'package:team_review_kit/src/ui/place_locator.dart';
import 'package:team_review_kit/src/ui/place_sight.dart';
import 'package:team_review_kit/src/ui/selection_outline.dart';

typedef PlacedCardBuilder = Widget Function(
  BuildContext context, {
  required CardSpot spot,
  required PlaceSight sight,
});

/// Outlines a comment's place under the card that [builder] makes, and tells
/// the card where to stand so it does not cover the place.
class LocatedPlace extends StatefulWidget {
  const new({
    required this.anchor,
    required this.builder,
    this.isPicking = false,
    super.key,
  });

  /// Null while no comment is open.
  final CommentAnchor? anchor;

  /// Whether the place was just picked. The app then waits, and the picked
  /// spot is outlined even if its element is gone.
  final bool isPicking;
  final PlacedCardBuilder builder;

  @override
  State<LocatedPlace> createState() => _LocatedPlaceState();
}

class _LocatedPlaceState extends State<LocatedPlace> {
  PlaceLocator? _locator;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_locator == null) _start();
  }

  @override
  void didUpdateWidget(LocatedPlace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isSame(widget.anchor, oldWidget.anchor)) return;
    _stop();
    _start();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  /// A live update brings the same place in a new object.
  static bool _isSame(CommentAnchor? one, CommentAnchor? other) =>
      one?.toJson().toString() == other?.toJson().toString();

  void _start() {
    final anchor = widget.anchor;
    if (anchor == null) return;
    _locator = PlaceLocator(
      pickerBuilder: CommentsScope.of(context).pickerBuilder,
      anchor: anchor,
    );
  }

  void _stop() {
    _locator?.dispose();
    _locator = null;
  }

  @override
  Widget build(BuildContext context) => _PlacedCard(
    anchor: widget.anchor,
    locator: _locator,
    isPicking: widget.isPicking,
    builder: widget.builder,
  );
}

/// Stands the card clear of the place [locator] finds, and builds it again
/// only when it has to move or the place comes in or out of sight.
class _PlacedCard extends StatefulWidget {
  const new({
    required this.anchor,
    required this.locator,
    required this.isPicking,
    required this.builder,
  });

  final CommentAnchor? anchor;
  final PlaceLocator? locator;
  final bool isPicking;
  final PlacedCardBuilder builder;

  @override
  State<_PlacedCard> createState() => _PlacedCardState();
}

class _PlacedCardState extends State<_PlacedCard> {
  /// Kept from when the place was found, so the card does not follow a scroll.
  Rect? _seen;
  PlaceSight _sight = .missing;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A keyboard or a turned phone moves the app too, once it is laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final place = widget.locator?.value;
      if (place != null && place != _seen) setState(() => _seen = place);
    });
  }

  @override
  void didUpdateWidget(_PlacedCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.locator == oldWidget.locator) return;
    oldWidget.locator?.removeListener(_onMoved);
    _follow();
  }

  @override
  void dispose() {
    widget.locator?.removeListener(_onMoved);
    super.dispose();
  }

  void _follow() {
    _seen = widget.isPicking ? widget.anchor?.rect : null;
    widget.locator?.addListener(_onMoved);
  }

  void _onMoved() {
    final place = widget.locator?.value;
    final isBack = place != null && _sight == .missing;
    if (!isBack && _spot.sightOf(place) == _sight) return;
    setState(() {
      if (isBack) _seen = place;
    });
  }

  CardSpot get _spot => .of(
    context,
    selection: switch ((widget.anchor, _seen)) {
      (final anchor?, final seen?) => anchor.selectionAt(seen),
      _ => null,
    },
  );

  @override
  Widget build(BuildContext context) {
    final colors = CommentsScope.of(context).colors;
    final _PlacedCard(:anchor, :locator, :isPicking, :builder) = widget;
    final spot = _spot;
    _sight = spot.sightOf(locator?.value);

    return Stack(
      fit: .expand,
      children: [
        if (anchor != null && locator != null)
          _PlaceOutline(
            anchor: anchor,
            locator: locator,
            colors: colors,
            isPicking: isPicking,
          ),
        builder(context, spot: spot, sight: _sight),
      ],
    );
  }
}

/// Moves with the place, without building the card again.
class _PlaceOutline extends StatelessWidget {
  const new({
    required this.anchor,
    required this.locator,
    required this.colors,
    required this.isPicking,
  });

  final CommentAnchor anchor;
  final PlaceLocator locator;
  final CommentsColors colors;
  final bool isPicking;

  @override
  Widget build(BuildContext context) => AbsorbPointer(
    absorbing: isPicking,
    child: IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: ValueListenableBuilder(
            valueListenable: locator,
            builder: (context, found, _) {
              final place = found ?? (isPicking ? anchor.rect : null);

              return place == null
                  ? const SizedBox.expand()
                  : SelectionOutline(
                      selection: anchor.selectionAt(place),
                      colors: colors,
                      isDimmed: isPicking,
                    );
            },
          ),
        ),
      ),
    ),
  );
}

extension _Outlined on CommentAnchor {
  Selection selectionAt(Rect place) =>
      (rect: place.inflate(SelectionOutline.air), name: elementName);
}
