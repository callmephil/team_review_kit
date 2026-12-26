import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/app_comment.dart';
import 'package:team_review_kit/src/ui/action_buttons.dart';
import 'package:team_review_kit/src/ui/comment_entry.dart';
import 'package:team_review_kit/src/ui/comment_status.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_message.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';
import 'package:team_review_kit/src/ui/feed_notice.dart';
import 'package:team_review_kit/src/ui/place_sight.dart';
import 'package:team_review_kit/src/ui/writing_box.dart';

/// One comment, its replies from the oldest on, and the box for the next one.
class CommentThread extends StatefulWidget {
  const new({
    required this.comment,
    required this.sight,
    required this.onDeleted,
    super.key,
  });

  final AppComment comment;

  final PlaceSight sight;
  final VoidCallback onDeleted;

  @override
  State<CommentThread> createState() => _CommentThreadState();
}

class _CommentThreadState extends State<CommentThread> {
  /// Of the card, so some of the conversation shows above a long reply.
  static const _replyShare = 0.6;

  final _scroll = ScrollController();

  String get _id => widget.comment.id;

  @override
  void didUpdateWidget(CommentThread oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isAnswered =
        widget.comment.replies.length > oldWidget.comment.replies.length;
    if (isAnswered && _isAtEnd) _showEnd();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Someone reading further up is left where they are.
  bool get _isAtEnd =>
      _scroll.hasClients && _scroll.position.extentAfter <= CommentsLook.target;

  void _showEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
  });

  void _leave() {
    if (mounted) widget.onDeleted();
  }

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:session, :strings, :colors) = CommentsScope.of(
      context,
    );
    final feed = session.feed;
    final comment = widget.comment;
    final isDeleted = feed.comments != null && feed.withId(_id) == null;

    return LayoutBuilder(
      builder: (context, room) => Column(
        crossAxisAlignment: .stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  const FeedNotice(),
                  Padding(
                    padding: const .fromLTRB(16, 12, 16, 4),
                    child: Column(
                      crossAxisAlignment: .stretch,
                      children: [
                        _Place(comment: comment, sight: widget.sight),
                        const SizedBox(height: CommentsLook.gap),
                        if (isDeleted)
                          CommentsMessage(strings.commentDeleted, isError: true)
                        else ...[
                          CommentEntry(
                            id: comment.id,
                            author: comment.author,
                            body: comment.body,
                            createdAt: comment.createdAt,
                            isEdited: comment.updatedAt != null,
                            appVersion: comment.appVersion,
                            deleteQuestion: strings.deleteCommentQuestion,
                            onSave: () => unawaited(session.saveComment(_id)),
                            onDelete: () => unawaited(
                              session.deleteComment(_id, onDeleted: _leave),
                            ),
                          ),
                          const SizedBox(height: CommentsLook.gap),
                          CommentStatus(comment: comment),
                          _ResolveButton(comment: comment),
                        ],
                      ],
                    ),
                  ),
                  if (!isDeleted) _Replies(comment: comment),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.line)),
            ),
            child: ConstrainedBox(
              constraints: .new(maxHeight: room.maxHeight * _replyShare),
              child: SingleChildScrollView(
                padding: const .all(CommentsLook.inset),
                child: WritingBox(
                  draft: session.replyTo(_id),
                  label: strings.replyHint,
                  hint: strings.replyHint,
                  isInline: true,
                  isClosed: isDeleted,
                  onSend: () =>
                      unawaited(session.sendReply(_id, onSent: _showEnd)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The place's name, and whether the person can see it now.
class _Place extends StatelessWidget {
  const new({required this.comment, required this.sight});

  final AppComment comment;
  final PlaceSight sight;

  @override
  Widget build(BuildContext context) {
    final scope = CommentsScope.of(context);
    final (:strings, :colors) = (strings: scope.strings, colors: scope.colors);
    final anchor = comment.anchor;

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Text(
          strings.placeOf(anchor),
          style: CommentsLook.text(color: colors.accent),
        ),
        ValueListenableBuilder(
          valueListenable: scope.screen,
          builder: (context, screen, _) =>
              CommentsMessage(switch ((sight, anchor.screen)) {
                (.clear, _) => strings.placeOutlined,
                (.covered, _) => strings.placeCovered,
                (.missing, final about?) when about != screen =>
                  strings.placeElsewhere(about),
                (.missing, _) => strings.placeNotVisible,
              }),
        ),
      ],
    );
  }
}

class _ResolveButton extends StatelessWidget {
  const new({required this.comment});

  final AppComment comment;

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:session, :strings) = CommentsScope.of(context);
    final id = comment.id;

    return comment.isResolved
        ? ActionButtons(
            action: session.reopeningOf(id),
            label: strings.reopen,
            pendingLabel: strings.reopening,
            failure: strings.reopenFailed,
            onPressed: () => unawaited(session.reopen(id)),
          )
        : ActionButtons(
            action: session.resolvingOf(id),
            label: strings.resolve,
            pendingLabel: strings.resolving,
            failure: strings.resolveFailed,
            onPressed: () => unawaited(session.resolve(id)),
          );
  }
}

class _Replies extends StatelessWidget {
  const new({required this.comment});

  final AppComment comment;

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:session, :strings, :colors) = CommentsScope.of(
      context,
    );

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        for (final reply in comment.replies)
          DecoratedBox(
            key: ValueKey(reply.id),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.line)),
            ),
            child: Padding(
              padding: const .fromLTRB(16, 12, 16, 8),
              child: CommentEntry(
                id: reply.id,
                author: reply.author,
                body: reply.body,
                createdAt: reply.createdAt,
                isEdited: reply.updatedAt != null,
                deleteQuestion: strings.deleteReplyQuestion,
                onSave: () => unawaited(
                  session.saveReply(commentId: comment.id, replyId: reply.id),
                ),
                onDelete: () => unawaited(
                  session.deleteReply(commentId: comment.id, replyId: reply.id),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
