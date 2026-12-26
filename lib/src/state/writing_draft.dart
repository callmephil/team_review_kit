import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/app_comment.dart';
import 'package:team_review_kit/src/model/comment_anchor.dart';
import 'package:team_review_kit/src/model/comment_reply.dart';
import 'package:team_review_kit/src/state/comment_action.dart';

/// Text being written, with its sending. It outlives the screen that shows
/// it, so closing the panel loses nothing.
base class WritingDraft {
  new({String text = ''}) : words = TextEditingController(text: text);

  final TextEditingController words;
  final CommentAction action = CommentAction();

  String get body => words.text.trim();

  void dispose() {
    words.dispose();
    action.dispose();
  }
}

/// A comment not stored yet, and the place it is about.
final class CommentDraft extends WritingDraft {
  new({required this.anchor});

  final CommentAnchor anchor;
  AppComment? _firstSent;

  /// What the first try sent. Later tries keep its id.
  AppComment firstSent(ValueGetter<AppComment> create) =>
      _firstSent ??= create();
}

/// A reply not stored yet.
final class ReplyDraft extends WritingDraft {
  CommentReply? _firstSent;

  CommentReply firstSent(ValueGetter<CommentReply> create) =>
      _firstSent ??= create();

  /// Empties the box for the next reply.
  void clear() {
    _firstSent = null;
    words.clear();
  }
}
