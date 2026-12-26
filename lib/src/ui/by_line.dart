import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/comment_person.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';

/// Who wrote something, when, and in which version of the app.
class ByLine extends StatelessWidget {
  const new({
    required this.author,
    required this.createdAt,
    required this.isEdited,
    this.appVersion,
    super.key,
  });

  final CommentPerson author;
  final DateTime createdAt;
  final bool isEdited;
  final String? appVersion;

  @override
  Widget build(BuildContext context) {
    final scope = CommentsScope.of(context);
    final quiet = CommentsLook.text(
      color: scope.colors.quietInk,
      weight: .w400,
      size: CommentsLook.small,
    );

    return Wrap(
      spacing: CommentsLook.gap,
      crossAxisAlignment: .end,
      children: [
        Text(
          author.nickname,
          style: CommentsLook.text(color: scope.colors.ink, weight: .w700),
        ),
        Text(context.timeOf(createdAt), style: quiet),
        if (appVersion case final version?)
          Text(scope.strings.version(version), style: quiet),
        if (isEdited) Text(scope.strings.edited, style: quiet),
      ],
    );
  }
}

extension CommentTimes on BuildContext {
  String timeOf(DateTime moment) => CommentsScope.of(this).strings.time(
    moment.toLocal(),
    now: .now(),
    is24Hour: MediaQuery.alwaysUse24HourFormatOf(this),
  );
}
