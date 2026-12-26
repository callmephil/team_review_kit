import 'package:team_review_kit/src/model/comment_anchor.dart';
import 'package:team_review_kit/src/model/comment_id.dart';
import 'package:team_review_kit/src/model/comment_person.dart';
import 'package:team_review_kit/src/model/comment_reply.dart';

/// A comment on one place of the app.
final class AppComment {
  const new({
    required this.id,
    required this.author,
    required this.body,
    required this.createdAt,
    required this.anchor,
    this.updatedAt,
    this.resolvedAt,
    this.resolvedBy,
    this.replies = const [],
    this.appVersion,
    this.device,
  });

  /// A comment written now, with an id of its own.
  factory create({
    required CommentPerson author,
    required String body,
    required CommentAnchor anchor,
    String? appVersion,
    String? device,
  }) => .new(
    id: CommentId.next(),
    author: author,
    body: body,
    createdAt: DateTime.now().toUtc(),
    anchor: anchor,
    appVersion: appVersion,
    device: device,
  );

  final String id;
  final CommentPerson author;
  final String body;
  final DateTime createdAt;

  /// Null until the comment is edited.
  final DateTime? updatedAt;
  final CommentAnchor anchor;
  final DateTime? resolvedAt;
  final CommentPerson? resolvedBy;

  /// Oldest first.
  final List<CommentReply> replies;
  final String? appVersion;
  final String? device;

  bool get isResolved => resolvedAt != null;
}
