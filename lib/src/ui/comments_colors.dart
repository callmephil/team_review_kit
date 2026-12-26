import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The colors the comments tool draws with. An app passes its own, so the
/// tool follows its theme.
@immutable
class CommentsColors {
  const new({
    required this.brightness,
    required this.surface,
    required this.ink,
    required this.quietInk,
    required this.line,
    required this.accent,
    required this.accentInk,
    required this.danger,
  });

  static const light = CommentsColors(
    brightness: .light,
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF1C1C21),
    quietInk: Color(0xFF5C5C66),
    line: Color(0xFFD9D9E0),
    accent: Color(0xFF4F46C8),
    accentInk: Color(0xFFFFFFFF),
    danger: Color(0xFFB3261E),
  );
  static const dark = CommentsColors(
    brightness: .dark,
    surface: Color(0xFF232329),
    ink: Color(0xFFF4F4F6),
    quietInk: Color(0xFFB4B4BF),
    line: Color(0xFF4A4A55),
    accent: Color(0xFFB3AEFF),
    accentInk: Color(0xFF1C1C21),
    danger: Color(0xFFFFB4AB),
  );

  /// Also picks the keyboard's light or dark look.
  final Brightness brightness;

  /// Behind the cards and the button.
  final Color surface;

  /// Text on [surface], and the quieter text beside it.
  final Color ink;
  final Color quietInk;

  /// Borders and dividers.
  final Color line;

  /// The outline of a picked element, links and the main button.
  final Color accent;

  /// Text on [accent].
  final Color accentInk;

  /// Failures and deleting.
  final Color danger;

  List<Object> get _values => [
    brightness,
    surface,
    ink,
    quietInk,
    line,
    accent,
    accentInk,
    danger,
  ];

  @override
  bool operator ==(Object other) =>
      other is CommentsColors && listEquals(other._values, _values);

  @override
  int get hashCode => Object.hashAll(_values);
}
