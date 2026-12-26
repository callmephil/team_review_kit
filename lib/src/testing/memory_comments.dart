import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:team_review_kit/src/model/app_comment.dart';
import 'package:team_review_kit/src/model/comment_person.dart';
import 'package:team_review_kit/src/model/comment_reply.dart';
import 'package:team_review_kit/src/model/comments_backend.dart';
import 'package:team_review_kit/src/testing/memory_failure.dart';

/// Comments several people share for as long as the app runs.
final class MemoryComments {
  new({
    required List<CommentPerson> people,
    List<AppComment> comments = const [],
    this.delay = Duration.zero,
  }) : _people = {for (final person in people) person.id: person},
       _comments = [...comments];

  /// How long each write takes.
  Duration delay;

  /// What happens to the next write, once.
  final nextFailure = ValueNotifier<MemoryFailure?>(null);

  final Map<String, CommentPerson> _people;
  List<AppComment> _comments;
  final _listeners = <MultiStreamController<List<AppComment>>>{};

  List<AppComment> get comments => .unmodifiable(_comments);

  int get listenerCount => _listeners.length;

  CommentPerson person(String id) =>
      _people[id] ?? (throw StateError('Nobody has the id $id.'));

  /// The same comments, as [personId] may use them.
  CommentsBackend backendOf(String personId) =>
      _MemoryBackend(store: this, personId: personId);

  /// Breaks every open stream, as a lost connection does.
  void breakStreams() {
    for (final listener in _listeners.toList()) {
      listener.addError(StateError('The connection was lost.'));
    }
  }

  Stream<List<AppComment>> _watch() => .multi((listener) {
    _listeners.add(listener);
    listener
      ..onCancel = () {
        _listeners.remove(listener);
      }
      ..add(_named);
  });

  Future<void> _write(List<AppComment> Function() change) async {
    final failure = nextFailure.value;
    nextFailure.value = null;
    if (delay > .zero) await Future<void>.delayed(delay);
    if (failure == .refused) throw StateError('Nothing was stored.');
    _comments = change();
    for (final listener in _listeners.toList()) {
      listener.add(_named);
    }
    if (failure == .answerLost) throw StateError('The answer was lost.');
  }

  /// Everyone under the nickname they have now.
  List<AppComment> get _named => [
    for (final comment in _comments)
      comment._with(
        author: person(comment.author.id),
        resolvedBy: switch (comment.resolvedBy) {
          final resolver? => person(resolver.id),
          null => null,
        },
        replies: [
          for (final reply in comment.replies)
            reply._with(author: person(reply.author.id)),
        ],
      ),
  ];
}

final class _MemoryBackend implements CommentsBackend {
  const new({required this._store, required this._personId});

  final MemoryComments _store;
  final String _personId;

  static DateTime get _now => .timestamp();

  @override
  Stream<List<AppComment>> watch() => _store._watch();

  @override
  Future<void> add(AppComment comment) => _store._write(
    () => [
      ..._store._comments,
      if (!_store._comments.any((it) => it.id == comment.id)) comment,
    ],
  );

  @override
  Future<void> edit({required String commentId, required String body}) =>
      _change(
        commentId,
        (it) => _own(it.author, () => it._with(body: body, updatedAt: _now)),
      );

  @override
  Future<void> delete({required String commentId}) => _store._write(
    () => [
      for (final comment in _store._comments)
        if (comment.id != commentId)
          comment
        else
          ..._own(comment.author, () => const []),
    ],
  );

  @override
  Future<void> resolve({required String commentId}) => _change(
    commentId,
    (it) => it.isResolved
        ? it
        : it._resolved(at: _now, by: _store.person(_personId)),
  );

  @override
  Future<void> reopen({required String commentId}) =>
      _change(commentId, (it) => it._resolved(at: null, by: null));

  @override
  Future<void> reply({
    required String commentId,
    required CommentReply reply,
  }) => _change(
    commentId,
    (it) => it._with(
      replies: [
        ...it.replies,
        if (!it.replies.any((kept) => kept.id == reply.id)) reply,
      ],
    ),
  );

  @override
  Future<void> editReply({
    required String commentId,
    required String replyId,
    required String body,
  }) => _change(
    commentId,
    (it) => it._with(
      replies: [
        for (final kept in it.replies)
          if (kept.id == replyId)
            _own(kept.author, () => kept._with(body: body, updatedAt: _now))
          else
            kept,
      ],
    ),
  );

  @override
  Future<void> deleteReply({
    required String commentId,
    required String replyId,
  }) => _change(
    commentId,
    (it) => it._with(
      replies: [
        for (final kept in it.replies)
          if (kept.id != replyId)
            kept
          else
            ..._own(kept.author, () => const []),
      ],
    ),
  );

  @override
  Future<void> rename({required String nickname}) => _store._write(() {
    _store._people[_personId] = .new(id: _personId, nickname: nickname);

    return _store._comments;
  });

  Future<void> _change(
    String commentId,
    AppComment Function(AppComment comment) change,
  ) => _store._write(() {
    if (!_store._comments.any((it) => it.id == commentId)) {
      throw StateError('That comment is gone.');
    }

    return [
      for (final comment in _store._comments)
        if (comment.id == commentId) change(comment) else comment,
    ];
  });

  T _own<T>(CommentPerson author, T Function() change) => author.id == _personId
      ? change()
      : throw StateError('Only its author may do that.');
}

extension _AppCommentChanges on AppComment {
  AppComment _with({
    CommentPerson? author,
    String? body,
    DateTime? updatedAt,
    CommentPerson? resolvedBy,
    List<CommentReply>? replies,
  }) => .new(
    id: id,
    author: author ?? this.author,
    body: body ?? this.body,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    anchor: anchor,
    resolvedAt: resolvedAt,
    resolvedBy: resolvedBy ?? this.resolvedBy,
    replies: replies ?? this.replies,
    appVersion: appVersion,
    device: device,
  );

  AppComment _resolved({required DateTime? at, required CommentPerson? by}) =>
      .new(
        id: id,
        author: author,
        body: body,
        createdAt: createdAt,
        updatedAt: updatedAt,
        anchor: anchor,
        resolvedAt: at,
        resolvedBy: by,
        replies: replies,
        appVersion: appVersion,
        device: device,
      );
}

extension _CommentReplyChanges on CommentReply {
  CommentReply _with({
    CommentPerson? author,
    String? body,
    DateTime? updatedAt,
  }) => .new(
    id: id,
    author: author ?? this.author,
    body: body ?? this.body,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
