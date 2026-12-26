import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/app_comment.dart';
import 'package:team_review_kit/src/ui/by_line.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';

/// Open, or resolved with who did it and when.
class CommentStatus extends StatelessWidget {
  const new({required this.comment, super.key});

  final AppComment comment;

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:strings, :colors) = CommentsScope.of(context);

    return Text(
      switch (comment.resolvedAt) {
        final at? => strings.resolvedBy(
          comment.resolvedBy?.nickname,
          context.timeOf(at),
        ),
        null => strings.open,
      },
      style: CommentsLook.text(
        color: comment.isResolved ? colors.quietInk : colors.ink,
        weight: .w600,
        size: CommentsLook.small,
      ),
    );
  }
}
