import 'dart:ui';

import 'package:team_review_kit/src/model/comment_anchor_kind.dart';

/// The place a comment is about, in the app and in its code. What a build
/// cannot know is null, such as the code line in a release build.
final class CommentAnchor {
  const new({
    required this.kind,
    required this.rect,
    required this.screenSize,
    this.screen,
    this.elementName,
    this.elementKey,
    this.ancestors = const [],
    this.text,
    this.codeFile,
    this.codeLine,
    this.codeColumn,
  });

  /// Throws a [FormatException] when the kind, place or size is missing.
  factory fromJson(Map<String, Object?> json) {
    if (json case {
      'kind': final String kind,
      'rect': {
        'left': final num left,
        'top': final num top,
        'width': final num width,
        'height': final num height,
      },
      'screenSize': {
        'width': final num screenWidth,
        'height': final num screenHeight,
      },
    }) {
      return CommentAnchor(
        kind: CommentAnchorKind.values.byName(kind),
        screen: json['screen'] as String?,
        elementName: json['elementName'] as String?,
        elementKey: json['elementKey'] as String?,
        ancestors: [
          ...(json['ancestors'] as List<Object?>? ?? const []).cast<String>(),
        ],
        text: json['text'] as String?,
        rect: Rect.fromLTWH(
          left.toDouble(),
          top.toDouble(),
          width.toDouble(),
          height.toDouble(),
        ),
        screenSize: Size(screenWidth.toDouble(), screenHeight.toDouble()),
        codeFile: json['codeFile'] as String?,
        codeLine: json['codeLine'] as int?,
        codeColumn: json['codeColumn'] as int?,
      );
    }
    throw const FormatException('Not the place of a comment');
  }

  final CommentAnchorKind kind;

  /// The route's name or path, as the app gives it.
  final String? screen;

  /// The widget's class, such as `SaveButton`. For an area or a screen, the
  /// smallest widget of the app that holds all of it.
  final String? elementName;
  final String? elementKey;

  /// The app's widgets around the element, outermost first.
  final List<String> ancestors;

  /// The element's visible label, cut short. Never what a person typed.
  final String? text;

  /// In logical pixels, from the top left of the screen.
  final Rect rect;
  final Size screenSize;

  /// Relative to the project, such as `lib/home_page.dart`.
  final String? codeFile;
  final int? codeLine;
  final int? codeColumn;

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    'screen': screen,
    'elementName': elementName,
    'elementKey': elementKey,
    'ancestors': ancestors,
    'text': text,
    'rect': {
      'left': rect.left,
      'top': rect.top,
      'width': rect.width,
      'height': rect.height,
    },
    'screenSize': {'width': screenSize.width, 'height': screenSize.height},
    'codeFile': codeFile,
    'codeLine': codeLine,
    'codeColumn': codeColumn,
  };
}
