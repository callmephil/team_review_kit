import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/pick/element_picker.dart';
import 'package:team_review_kit/src/state/comments_session.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';
import 'package:team_review_kit/src/ui/comments_strings.dart';

/// Hands the parts of the tool what all of them need.
class CommentsScope extends InheritedWidget {
  const new({
    required this.session,
    required this.screen,
    required this.pickerBuilder,
    required this.strings,
    required this.colors,
    required super.child,
    super.key,
  });

  final CommentsSession session;

  /// The screen the app shows now.
  final ValueListenable<String?> screen;

  /// Asked for at each use, as the app may change in between.
  final ValueGetter<ElementPicker> pickerBuilder;
  final CommentsStrings strings;
  final CommentsColors colors;

  static CommentsScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CommentsScope>()!;

  @override
  bool updateShouldNotify(CommentsScope oldWidget) =>
      session != oldWidget.session ||
      screen != oldWidget.screen ||
      strings != oldWidget.strings ||
      colors != oldWidget.colors;
}
