import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:team_review_kit/src/model/app_comment.dart';
import 'package:team_review_kit/src/model/comments_backend.dart';

/// Every comment, kept current by one subscription to the backend.
final class CommentsFeed extends ChangeNotifier {
  new(this._backend) {
    _listen();
  }

  CommentsBackend _backend;
  StreamSubscription<List<AppComment>>? _subscription;
  List<AppComment>? _comments;
  bool _hasFailed = false;

  /// Newest first. Null until the first ones arrive.
  List<AppComment>? get comments => _comments;

  /// Whether the live updates stopped. What arrived before stays.
  bool get hasFailed => _hasFailed;

  AppComment? withId(String id) =>
      _comments?.where((it) => it.id == id).firstOrNull;

  int openCountOn(String? screen) =>
      _comments
          ?.where((it) => !it.isResolved && it.anchor.screen == screen)
          .length ??
      0;

  void switchTo(CommentsBackend backend) {
    _backend = backend;
    _comments = null;
    retry();
  }

  void retry() {
    _hasFailed = false;
    _listen();
    notifyListeners();
  }

  void _listen() {
    _stop();
    try {
      _subscription = _backend.watch().listen(
        _show,
        onError: (Object _) => _fail(),
        onDone: _fail,
      );
    } on Object {
      _hasFailed = true;
    }
  }

  void _show(List<AppComment> latest) {
    _comments = [...latest]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _hasFailed = false;
    notifyListeners();
  }

  void _fail() {
    _hasFailed = true;
    notifyListeners();
  }

  void _stop() {
    // A backend that cannot close its old stream has nothing left to tell.
    _subscription?.cancel().ignore();
    _subscription = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}
