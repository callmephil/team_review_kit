import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/comment_anchor.dart';
import 'package:team_review_kit/src/state/comments_session.dart';
import 'package:team_review_kit/src/ui/comment_button.dart';
import 'package:team_review_kit/src/ui/comment_composer.dart';
import 'package:team_review_kit/src/ui/comments_panel.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';
import 'package:team_review_kit/src/ui/selection_layer.dart';

enum _Showing { button, selection, panel }

/// The button, and what it opens: the selection, the composer after a pick,
/// or the panel.
class CommentsTool extends StatefulWidget {
  const new({required this.onPicked, super.key});

  final ValueChanged<CommentAnchor>? onPicked;

  @override
  State<CommentsTool> createState() => _CommentsToolState();
}

class _CommentsToolState extends State<CommentsTool> {
  _Showing _showing = .button;

  void _show(_Showing showing) => setState(() => _showing = showing);

  void _select() {
    // A keyboard left open would hide the lower part of the app.
    FocusManager.instance.primaryFocus?.unfocus();
    _show(.selection);
  }

  void _pick(CommentsSession session, CommentAnchor anchor) {
    session.compose(anchor);
    _show(.button);
    widget.onPicked?.call(anchor);
  }

  @override
  Widget build(BuildContext context) {
    final scope = CommentsScope.of(context);
    final session = scope.session;

    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final draft = session.composing;

        return Stack(
          fit: .expand,
          children: [
            // Kept while hidden, so the button stays where it was dragged.
            Offstage(
              offstage: _showing != .button || draft != null,
              child: _CountedButton(
                onAdd: _select,
                onOpen: () => _show(.panel),
              ),
            ),
            if (draft != null)
              CommentComposer(key: ObjectKey(draft), draft: draft)
            else
              ...switch (_showing) {
                .button => const [],
                .selection => [
                  SelectionLayer(
                    pickerBuilder: scope.pickerBuilder,
                    strings: scope.strings,
                    colors: scope.colors,
                    onPicked: (anchor) => _pick(session, anchor),
                    onCancel: () => _show(.button),
                  ),
                ],
                .panel => [
                  CommentsPanel(onAdd: _select, onClose: () => _show(.button)),
                ],
              },
          ],
        );
      },
    );
  }
}

class _CountedButton extends StatelessWidget {
  const new({required this.onAdd, required this.onOpen});

  final VoidCallback onAdd;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:session, :screen, :strings, :colors) =
        CommentsScope.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([session.feed, screen]),
      builder: (context, _) => CommentButton(
        strings: strings,
        colors: colors,
        openHere: session.feed.openCountOn(screen.value),
        hasFailed: session.feed.hasFailed,
        onAdd: onAdd,
        onOpen: onOpen,
      ),
    );
  }
}
