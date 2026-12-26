import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_tap.dart';

/// One of a few answers side by side.
class CommentsChoice extends StatelessWidget {
  const new({
    required this.label,
    required this.isChosen,
    required this.colors,
    required this.onPressed,
    super.key,
  });

  final String label;
  final bool isChosen;
  final CommentsColors colors;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => CommentsTap(
    colors: colors,
    isSelected: isChosen,
    onPressed: onPressed,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: isChosen ? colors.accent : null,
        borderRadius: .circular(CommentsLook.smallCorner),
      ),
      child: Padding(
        padding: const .all(4),
        child: Center(
          heightFactor: 1,
          child: Text(
            label,
            textAlign: .center,
            style: CommentsLook.text(
              color: isChosen ? colors.accentInk : colors.ink,
            ),
          ),
        ),
      ),
    ),
  );
}
