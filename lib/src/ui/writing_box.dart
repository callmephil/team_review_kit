import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/comment_limits.dart';
import 'package:team_review_kit/src/state/writing_draft.dart';
import 'package:team_review_kit/src/ui/comments_field.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_message.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';
import 'package:team_review_kit/src/ui/comments_text_button.dart';

/// A field with the button that stores what it holds. When that fails, the
/// text stays and the button tries again.
class WritingBox extends StatelessWidget {
  const new({
    required this.draft,
    required this.label,
    required this.onSend,
    this.hint = '',
    this.isSaving = false,
    this.isSingleLine = false,
    this.hasAutofocus = false,
    this.isClosed = false,
    this.isInline = false,
    this.onCancel,
    super.key,
  });

  final WritingDraft draft;
  final String label;
  final String hint;

  /// Whether this changes something stored, rather than sending a new one.
  final bool isSaving;

  /// A nickname, rather than a text.
  final bool isSingleLine;
  final bool hasAutofocus;

  /// Whether there is nothing left to send to. The text can still be copied.
  final bool isClosed;

  /// Whether the button sits beside the field.
  final bool isInline;
  final VoidCallback onSend;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final scope = CommentsScope.of(context);
    final (:strings, :colors) = (strings: scope.strings, colors: scope.colors);

    return ListenableBuilder(
      listenable: Listenable.merge([draft.words, draft.action]),
      builder: (context, _) {
        final status = draft.action.value;
        final over =
            draft.body.runes.length -
            (isSingleLine ? CommentLimits.nickname : CommentLimits.body);
        final canSend =
            !isClosed &&
            !status.isPending &&
            draft.body.isNotEmpty &&
            over <= 0;

        final field = CommentsField(
          controller: draft.words,
          label: label,
          hint: hint,
          colors: colors,
          isReadOnly: status.isPending || isClosed,
          isSingleLine: isSingleLine,
          hasAutofocus: hasAutofocus,
        );
        final button = CommentsTextButton(
          label: switch (status) {
            .idle => isSaving ? strings.save : strings.send,
            .pending => isSaving ? strings.saving : strings.sending,
            .failed => strings.retry,
          },
          colors: colors,
          tone: .filled,
          onPressed: canSend ? onSend : null,
        );

        return Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            if (isInline)
              Row(
                crossAxisAlignment: .end,
                spacing: CommentsLook.gap,
                children: [
                  Expanded(child: field),
                  button,
                ],
              )
            else
              field,
            if (over > 0) CommentsMessage(strings.tooLong(over), isError: true),
            if (status.isFailed)
              CommentsMessage(
                isSaving ? strings.saveFailed : strings.sendFailed,
                isError: true,
              ),
            if (!isInline) ...[
              const SizedBox(height: CommentsLook.gap),
              Wrap(
                alignment: .end,
                spacing: CommentsLook.buttonGap,
                children: [
                  if (onCancel case final cancel?)
                    CommentsTextButton(
                      label: strings.cancel,
                      colors: colors,
                      onPressed: cancel,
                    ),
                  button,
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
