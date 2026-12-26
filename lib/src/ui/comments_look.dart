import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';

/// The sizes and text of the comments tool.
abstract final class CommentsLook {
  static const target = 44.0;
  static const margin = 12.0;
  static const corner = 14.0;
  static const smallCorner = 8.0;
  static const gap = 8.0;

  /// From the edge of a card to what it holds.
  static const inset = 16.0;

  /// Between two buttons that are only words.
  static const buttonGap = 20.0;

  /// Text sizes beside the usual 14.
  static const small = 12.0;
  static const input = 16.0;
  static const largestText = 2.0;
  static const _fade = Duration(milliseconds: 200);

  /// Complete on its own, as no text style reaches the tool from the app.
  static TextStyle text({
    required Color color,
    FontWeight weight = .w500,
    double size = 14,
  }) => .new(
    inherit: false,
    color: color,
    fontSize: size,
    height: 1.3,
    fontWeight: weight,
    textBaseline: .alphabetic,
    decoration: .none,
  );

  static Duration fadeOf(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? .zero : _fade;
}

extension RaisedCard on CommentsColors {
  static const _shadow = [
    BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 4)),
  ];

  BoxDecoration raised(double radius) {
    final edge = Border.all(color: line);
    final corners = BorderRadius.circular(radius);

    return .new(
      color: surface,
      border: edge,
      borderRadius: corners,
      boxShadow: _shadow,
    );
  }
}
