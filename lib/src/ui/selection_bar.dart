import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/comment_anchor_kind.dart';
import 'package:team_review_kit/src/ui/comments_choice.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';
import 'package:team_review_kit/src/ui/comments_glyph_button.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_strings.dart';

/// The choice between an element, an area and the whole screen.
class SelectionBar extends StatelessWidget {
  const new({
    required this.chosen,
    required this.strings,
    required this.colors,
    required this.onChosen,
    required this.onCancel,
    super.key,
  });

  static const _widest = 420.0;
  static const _largestText = 1.6;

  final CommentAnchorKind chosen;
  final CommentsStrings strings;
  final CommentsColors colors;
  final ValueChanged<CommentAnchorKind> onChosen;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final hint = chosen.isArea ? strings.areaHint : strings.elementHint;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _largestText,
      child: ConstrainedBox(
        constraints: const .new(maxWidth: _widest),
        child: DecoratedBox(
          decoration: colors.raised(CommentsLook.corner),
          child: Padding(
            padding: const .all(6),
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              children: [
                Padding(
                  padding: const .fromLTRB(8, 6, 8, 8),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      hint,
                      textAlign: .center,
                      style: CommentsLook.text(
                        color: colors.quietInk,
                        weight: .w400,
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final kind in CommentAnchorKind.values)
                      Expanded(
                        child: CommentsChoice(
                          label: switch (kind) {
                            .element => strings.element,
                            .area => strings.area,
                            .screen => strings.screen,
                          },
                          isChosen: kind == chosen,
                          colors: colors,
                          onPressed: () => onChosen(kind),
                        ),
                      ),
                    CommentsGlyphButton(
                      shape: .cross,
                      label: strings.cancel,
                      colors: colors,
                      onPressed: onCancel,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
