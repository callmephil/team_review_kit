import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';
import 'package:team_review_kit/src/ui/comments_glyph.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_tap.dart';

class CommentsGlyphButton extends StatelessWidget {
  const new({
    required this.shape,
    required this.label,
    required this.colors,
    required this.onPressed,
    this.color,
    super.key,
  });

  final CommentsGlyphShape shape;
  final String label;
  final CommentsColors colors;
  final Color? color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => CommentsTap(
    colors: colors,
    label: label,
    onPressed: onPressed,
    child: SizedBox.square(
      dimension: CommentsLook.target,
      child: Center(
        child: CommentsGlyph(shape: shape, color: color ?? colors.quietInk),
      ),
    ),
  );
}
