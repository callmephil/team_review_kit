import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/ui/card_spot.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';

/// A card over the app, at the [spot] that suits what it is about.
class DockedCard extends StatelessWidget {
  const new({
    required this.colors,
    required this.spot,
    required this.child,
    this.isFilled = true,
    super.key,
  });

  final CommentsColors colors;
  final CardSpot spot;

  /// Whether the card keeps its full height however little it holds.
  final bool isFilled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final CardSpot(:taken, :alignment, :size) = spot;

    return Padding(
      padding: taken,
      child: AnimatedAlign(
        duration: CommentsLook.fadeOf(context),
        curve: Curves.easeOutCubic,
        alignment: alignment,
        child: ConstrainedBox(
          constraints: .new(
            maxWidth: size.width,
            minHeight: isFilled ? size.height : 0,
            maxHeight: size.height,
          ),
          child: _Arriving(
            child: DecoratedBox(
              decoration: colors.raised(CommentsLook.corner),
              child: ClipRRect(
                borderRadius: .circular(CommentsLook.corner),
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: CommentsLook.largestText,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Arriving extends StatelessWidget {
  const new({required this.child});

  static const _rise = 16.0;

  final Widget child;

  // The builder changes the tween it is given, so each build makes one.
  static Tween<double> get _arrival => .new(begin: 0, end: 1);

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: _arrival,
    duration: CommentsLook.fadeOf(context),
    curve: Curves.easeOutCubic,
    builder: (context, shown, card) => Opacity(
      opacity: shown,
      child: Transform.translate(
        offset: Offset(0, _rise * (1 - shown)),
        child: card,
      ),
    ),
    child: child,
  );
}
