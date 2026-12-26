import 'package:team_review_kit/src/model/app_comment.dart';
import 'package:team_review_kit/src/model/comment_reply.dart';

/// Where the app keeps comments. Each action completes once it is stored, and
/// throws when it is not.
abstract interface class CommentsBackend {
  /// Every comment with its replies, sent again after each change by anyone. An
  /// error, or the end of the stream, tells the person that updates stopped.
  Stream<List<AppComment>> watch();

  /// Called again with the same id after a failure, and then keeps one copy.
  Future<void> add(AppComment comment);

  Future<void> edit({required String commentId, required String body});

  Future<void> delete({required String commentId});

  Future<void> resolve({required String commentId});

  Future<void> reopen({required String commentId});

  /// Called again with the same id after a failure, and then keeps one copy.
  Future<void> reply({required String commentId, required CommentReply reply});

  Future<void> editReply({
    required String commentId,
    required String replyId,
    required String body,
  });

  Future<void> deleteReply({
    required String commentId,
    required String replyId,
  });

  /// Changes the nickname of the person who is signed in.
  Future<void> rename({required String nickname});
}
