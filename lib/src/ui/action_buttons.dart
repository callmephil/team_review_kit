import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/state/comment_action.dart';
import 'package:team_review_kit/src/ui/button_tone.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_message.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';
import 'package:team_review_kit/src/ui/comments_text_button.dart';

/// The button of one action with its own waiting and failed looks, and any
/// other buttons beside it.
class ActionButtons extends StatelessWidget {
  const new({
    required this.action,
    required this.label,
    required this.pendingLabel,
    required this.failure,
    required this.onPressed,
    this.tone = .plain,
    this.beside = const [],
    super.key,
  });

  final CommentAction action;
  final String label;
  final String pendingLabel;
  final String failure;
  final ButtonTone tone;
  final VoidCallback onPressed;
  final List<Widget> beside;

  @override
  Widget build(BuildContext context) {
    final scope = CommentsScope.of(context);

    return ValueListenableBuilder(
      valueListenable: action,
      builder: (context, status, _) => Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          if (status.isFailed) CommentsMessage(failure, isError: true),
          Wrap(
            spacing: CommentsLook.buttonGap,
            children: [
              CommentsTextButton(
                label: switch (status) {
                  .idle => label,
                  .pending => pendingLabel,
                  .failed => scope.strings.retry,
                },
                colors: scope.colors,
                tone: tone,
                onPressed: status.isPending ? null : onPressed,
              ),
              ...beside,
            ],
          ),
        ],
      ),
    );
  }
}
