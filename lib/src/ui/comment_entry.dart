import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/comment_person.dart';
import 'package:team_review_kit/src/ui/action_buttons.dart';
import 'package:team_review_kit/src/ui/by_line.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';
import 'package:team_review_kit/src/ui/comments_text_button.dart';
import 'package:team_review_kit/src/ui/writing_box.dart';

/// What one person wrote, a comment or a reply, with what they may do to it.
class CommentEntry extends StatelessWidget {
  const new({
    required this.id,
    required this.author,
    required this.body,
    required this.createdAt,
    required this.isEdited,
    required this.deleteQuestion,
    required this.onSave,
    required this.onDelete,
    this.appVersion,
    super.key,
  });

  final String id;
  final CommentPerson author;
  final String body;
  final DateTime createdAt;
  final bool isEdited;
  final String deleteQuestion;
  final VoidCallback onSave;
  final VoidCallback onDelete;
  final String? appVersion;

  @override
  Widget build(BuildContext context) {
    final scope = CommentsScope.of(context);
    final session = scope.session;
    final editing = session.editOf(id);

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        ByLine(
          author: author,
          createdAt: createdAt,
          isEdited: isEdited,
          appVersion: appVersion,
        ),
        const SizedBox(height: 4),
        if (editing != null)
          WritingBox(
            draft: editing,
            label: scope.strings.edit,
            isSaving: true,
            hasAutofocus: true,
            onSend: onSave,
            onCancel: () => session.stopEditing(id),
          )
        else ...[
          Text(
            body,
            style: CommentsLook.text(
              color: scope.colors.ink,
              weight: .w400,
              size: CommentsLook.input,
            ),
          ),
          if (session.isOwn(author))
            _OwnActions(
              id: id,
              body: body,
              deleteQuestion: deleteQuestion,
              onDelete: onDelete,
            ),
        ],
      ],
    );
  }
}

class _OwnActions extends StatefulWidget {
  const new({
    required this.id,
    required this.body,
    required this.deleteQuestion,
    required this.onDelete,
  });

  final String id;
  final String body;
  final String deleteQuestion;
  final VoidCallback onDelete;

  @override
  State<_OwnActions> createState() => _OwnActionsState();
}

class _OwnActionsState extends State<_OwnActions> {
  bool _isAsking = false;

  void _ask({required bool isAsking}) => setState(() => _isAsking = isAsking);

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:session, :strings, :colors) = CommentsScope.of(
      context,
    );
    final deleting = session.deletingOf(widget.id);
    if (!_isAsking && deleting.value.isIdle) {
      return Wrap(
        spacing: CommentsLook.buttonGap,
        children: [
          CommentsTextButton(
            label: strings.edit,
            colors: colors,
            onPressed: () => session.startEditing(widget.id, body: widget.body),
          ),
          CommentsTextButton(
            label: strings.delete,
            colors: colors,
            tone: .danger,
            onPressed: () => _ask(isAsking: true),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        const SizedBox(height: CommentsLook.gap),
        Semantics(
          liveRegion: true,
          child: Text(
            widget.deleteQuestion,
            style: CommentsLook.text(color: colors.ink, weight: .w600),
          ),
        ),
        ActionButtons(
          action: deleting,
          label: strings.delete,
          pendingLabel: strings.deleting,
          failure: strings.deleteFailed,
          tone: .danger,
          onPressed: widget.onDelete,
          beside: [
            CommentsTextButton(
              label: strings.cancel,
              colors: colors,
              onPressed: () {
                deleting.forget();
                _ask(isAsking: false);
              },
            ),
          ],
        ),
      ],
    );
  }
}
