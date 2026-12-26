import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/state/writing_draft.dart';
import 'package:team_review_kit/src/ui/card_header.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';
import 'package:team_review_kit/src/ui/comments_text_button.dart';
import 'package:team_review_kit/src/ui/docked_card.dart';
import 'package:team_review_kit/src/ui/escape_listener.dart';
import 'package:team_review_kit/src/ui/located_place.dart';
import 'package:team_review_kit/src/ui/writing_box.dart';

/// Writes a new comment beside the place it is about.
class CommentComposer extends StatefulWidget {
  const new({required this.draft, super.key});

  final CommentDraft draft;

  @override
  State<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends State<CommentComposer> {
  bool _isLeaving = false;

  void _setLeaving({required bool isLeaving}) =>
      setState(() => _isLeaving = isLeaving);

  /// Only an empty box closes without asking.
  void _leave() {
    if (widget.draft.body.isEmpty) {
      CommentsScope.of(context).session.stopComposing();
    } else {
      _setLeaving(isLeaving: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:session, :strings, :colors) = CommentsScope.of(
      context,
    );
    final draft = widget.draft;

    return EscapeListener(
      onEscape: _leave,
      child: FocusScope(
        child: LocatedPlace(
          anchor: draft.anchor,
          isPicking: true,
          builder: (context, {required spot, required sight}) => DockedCard(
            colors: colors,
            spot: spot,
            isFilled: false,
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              children: [
                CardHeader(title: strings.newComment, onClose: _leave),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const .all(CommentsLook.inset),
                    child: Column(
                      crossAxisAlignment: .stretch,
                      children: [
                        Text(
                          strings.placeOf(draft.anchor),
                          style: CommentsLook.text(color: colors.accent),
                        ),
                        const SizedBox(height: CommentsLook.gap),
                        WritingBox(
                          draft: draft,
                          label: strings.newComment,
                          hint: strings.commentHint,
                          hasAutofocus: true,
                          onSend: () => unawaited(session.sendComment(draft)),
                        ),
                        if (_isLeaving)
                          _DiscardQuestion(
                            onDiscard: session.stopComposing,
                            onKeep: () => _setLeaving(isLeaving: false),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DiscardQuestion extends StatelessWidget {
  const new({required this.onDiscard, required this.onKeep});

  final VoidCallback onDiscard;
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:strings, :colors) = CommentsScope.of(context);

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            strings.discardQuestion,
            style: CommentsLook.text(color: colors.ink, weight: .w600),
          ),
        ),
        Wrap(
          spacing: CommentsLook.buttonGap,
          children: [
            CommentsTextButton(
              label: strings.discard,
              colors: colors,
              tone: .danger,
              onPressed: onDiscard,
            ),
            CommentsTextButton(
              label: strings.keepWriting,
              colors: colors,
              onPressed: onKeep,
            ),
          ],
        ),
      ],
    );
  }
}
