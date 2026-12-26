import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';

/// A line that says how things are, read out when it appears.
class CommentsMessage extends StatelessWidget {
  const new(this.words, {this.isError = false, super.key});

  final String words;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = CommentsScope.of(context).colors;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: const .symmetric(vertical: 6),
        child: Text(
          words,
          style: CommentsLook.text(
            color: isError ? colors.danger : colors.quietInk,
          ),
        ),
      ),
    );
  }
}
