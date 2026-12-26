import 'package:flutter/foundation.dart';
import 'package:team_review_kit/src/model/app_comment.dart';
import 'package:team_review_kit/src/model/comment_anchor.dart';
import 'package:team_review_kit/src/model/comment_person.dart';
import 'package:team_review_kit/src/model/comment_reply.dart';
import 'package:team_review_kit/src/model/comments_backend.dart';
import 'package:team_review_kit/src/state/comment_action.dart';
import 'package:team_review_kit/src/state/comments_feed.dart';
import 'package:team_review_kit/src/state/writing_draft.dart';

enum _Asked { resolve, reopen, delete }

/// What one signed-in person reads, writes and waits for. It tells its
/// listeners when a draft opens or closes and when the nickname changes.
final class CommentsSession extends ChangeNotifier {
  new({
    required this._backend,
    required this._person,
    this.appVersion,
    this.device,
  }) : feed = CommentsFeed(_backend);

  final CommentsFeed feed;
  String? appVersion;
  String? device;

  CommentsBackend _backend;
  CommentPerson _person;
  CommentDraft? _composing;
  WritingDraft? _renaming;
  final _replies = <String, ReplyDraft>{};
  final _edits = <String, WritingDraft>{};
  final _asked = <(_Asked, String), CommentAction>{};

  CommentPerson get person => _person;
  CommentDraft? get composing => _composing;
  WritingDraft? get renaming => _renaming;

  bool isOwn(CommentPerson writer) => writer.id == _person.id;

  WritingDraft? editOf(String id) => _edits[id];

  ReplyDraft replyTo(String commentId) =>
      _replies.putIfAbsent(commentId, ReplyDraft.new);

  CommentAction resolvingOf(String commentId) => _actionOf(.resolve, commentId);

  CommentAction reopeningOf(String commentId) => _actionOf(.reopen, commentId);

  CommentAction deletingOf(String id) => _actionOf(.delete, id);

  CommentAction _actionOf(_Asked asked, String id) =>
      _asked.putIfAbsent((asked, id), CommentAction.new);

  void meet({
    required CommentsBackend backend,
    required CommentPerson signedIn,
    required bool isNewNickname,
  }) {
    if (isNewNickname) _person = signedIn;
    if (identical(backend, _backend)) return;
    _backend = backend;
    feed.switchTo(backend);
  }

  void compose(CommentAnchor anchor) {
    _composing?.dispose();
    _composing = CommentDraft(anchor: anchor);
    notifyListeners();
  }

  void stopComposing() {
    final closed = _composing;
    _composing = null;
    notifyListeners();
    closed?.dispose();
  }

  Future<void> sendComment(CommentDraft draft) async {
    final body = draft.body;
    await draft.action.run(() async {
      final first = draft.firstSent(
        () => .create(
          author: _person,
          body: body,
          anchor: draft.anchor,
          appVersion: appVersion,
          device: device,
        ),
      );
      final isSame = first.body == body;
      await _backend.add(isSame ? first : first._saying(body));
      // The first try may have been stored although its answer was lost, and
      // the backend then keeps that copy with the old text.
      if (!isSame) await _backend.edit(commentId: first.id, body: body);
    }, onStored: stopComposing);
  }

  Future<void> sendReply(String commentId, {VoidCallback? onSent}) {
    final draft = replyTo(commentId);
    final body = draft.body;

    return draft.action.run(
      () async {
        final first = draft.firstSent(
          () => .create(author: _person, body: body),
        );
        final isSame = first.body == body;
        await _backend.reply(
          commentId: commentId,
          reply: isSame ? first : first._saying(body),
        );
        if (!isSame) {
          await _backend.editReply(
            commentId: commentId,
            replyId: first.id,
            body: body,
          );
        }
      },
      onStored: () {
        draft.clear();
        onSent?.call();
      },
    );
  }

  void startEditing(String id, {required String body}) {
    _edits.putIfAbsent(id, () => WritingDraft(text: body));
    notifyListeners();
  }

  void stopEditing(String id) {
    final closed = _edits.remove(id);
    notifyListeners();
    closed?.dispose();
  }

  Future<void> saveComment(String commentId) => _saveEdit(
    commentId,
    (body) => _backend.edit(commentId: commentId, body: body),
  );

  Future<void> saveReply({
    required String commentId,
    required String replyId,
  }) => _saveEdit(
    replyId,
    (body) =>
        _backend.editReply(commentId: commentId, replyId: replyId, body: body),
  );

  Future<void> _saveEdit(String id, AsyncValueSetter<String> save) async {
    final draft = _edits[id];
    if (draft == null) return;
    final body = draft.body;
    await draft.action.run(() => save(body), onStored: () => stopEditing(id));
  }

  void startRenaming() {
    _renaming ??= WritingDraft(text: _person.nickname);
    notifyListeners();
  }

  void stopRenaming() {
    final closed = _renaming;
    _renaming = null;
    notifyListeners();
    closed?.dispose();
  }

  Future<void> rename() async {
    final draft = _renaming;
    if (draft == null) return;
    final nickname = draft.body;
    await draft.action.run(
      () => _backend.rename(nickname: nickname),
      onStored: () {
        _person = .new(id: _person.id, nickname: nickname);
        stopRenaming();
      },
    );
  }

  Future<void> resolve(String commentId) =>
      resolvingOf(commentId).run(() => _backend.resolve(commentId: commentId));

  Future<void> reopen(String commentId) =>
      reopeningOf(commentId).run(() => _backend.reopen(commentId: commentId));

  Future<void> deleteComment(String commentId, {VoidCallback? onDeleted}) =>
      deletingOf(
        commentId,
      ).run(() => _backend.delete(commentId: commentId), onStored: onDeleted);

  Future<void> deleteReply({
    required String commentId,
    required String replyId,
  }) => deletingOf(replyId)
      .run(() => _backend.deleteReply(commentId: commentId, replyId: replyId));

  @override
  void dispose() {
    feed.dispose();
    _composing?.dispose();
    _renaming?.dispose();
    for (final draft in [..._replies.values, ..._edits.values]) {
      draft.dispose();
    }
    for (final action in _asked.values) {
      action.dispose();
    }
    super.dispose();
  }
}

extension _AppCommentSaying on AppComment {
  AppComment _saying(String text) => .new(
    id: id,
    author: author,
    body: text,
    createdAt: createdAt,
    anchor: anchor,
    appVersion: appVersion,
    device: device,
  );
}

extension _CommentReplySaying on CommentReply {
  CommentReply _saying(String text) =>
      .new(id: id, author: author, body: text, createdAt: createdAt);
}
