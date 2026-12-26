import 'package:team_review_kit/src/model/comment_id.dart';
import 'package:team_review_kit/src/model/comment_person.dart';

/// An answer to a comment.
final class CommentReply {
  const new({
    required this.id,
    required this.author,
    required this.body,
    required this.createdAt,
    this.updatedAt,
  });

  /// A reply written now, with an id of its own.
  factory create({required CommentPerson author, required String body}) => .new(
    id: CommentId.next(),
    author: author,
    body: body,
    createdAt: DateTime.now().toUtc(),
  );

  final String id;
  final CommentPerson author;
  final String body;
  final DateTime createdAt;

  /// Null until the reply is edited.
  final DateTime? updatedAt;
}
