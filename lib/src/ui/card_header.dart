import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/ui/comments_glyph_button.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';

/// The title of a card, with the way back and the way out.
class CardHeader extends StatelessWidget {
  const new({
    required this.title,
    required this.onClose,
    this.onBack,
    this.onAdd,
    super.key,
  });

  final String title;
  final VoidCallback onClose;
  final VoidCallback? onBack;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:strings, :colors) = CommentsScope.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.line)),
      ),
      child: Row(
        children: [
          if (onBack case final back?)
            CommentsGlyphButton(
              shape: .back,
              label: strings.back,
              colors: colors,
              onPressed: back,
            )
          else
            const SizedBox(width: CommentsLook.inset),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: .ellipsis,
                style: CommentsLook.text(
                  color: colors.ink,
                  weight: .w700,
                  size: CommentsLook.input,
                ),
              ),
            ),
          ),
          if (onAdd case final add?)
            CommentsGlyphButton(
              shape: .plus,
              label: strings.addComment,
              colors: colors,
              color: colors.accent,
              onPressed: add,
            ),
          CommentsGlyphButton(
            shape: .cross,
            label: strings.close,
            colors: colors,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
