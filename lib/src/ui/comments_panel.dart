import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/app_comment.dart';
import 'package:team_review_kit/src/ui/card_header.dart';
import 'package:team_review_kit/src/ui/card_spot.dart';
import 'package:team_review_kit/src/ui/comment_list.dart';
import 'package:team_review_kit/src/ui/comment_thread.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';
import 'package:team_review_kit/src/ui/docked_card.dart';
import 'package:team_review_kit/src/ui/escape_listener.dart';
import 'package:team_review_kit/src/ui/located_place.dart';
import 'package:team_review_kit/src/ui/place_sight.dart';
import 'package:team_review_kit/src/ui/writing_box.dart';

/// The comments, one comment with its replies, or the nickname, in a card over
/// the app. The app stays usable around it.
class CommentsPanel extends StatefulWidget {
  const new({required this.onAdd, required this.onClose, super.key});

  final VoidCallback onAdd;
  final VoidCallback onClose;

  @override
  State<CommentsPanel> createState() => _CommentsPanelState();
}

class _CommentsPanelState extends State<CommentsPanel> {
  final _scrolls = PageStorageBucket();

  /// Kept here, so it is still chosen on the way back from a comment.
  final _filter = ValueNotifier<CommentFilter>((
    isResolved: false,
    isEverywhere: false,
  ));

  /// Kept as it was last seen, so a reply being written survives the comment
  /// being deleted by somebody else.
  AppComment? _opened;

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  void _open(AppComment? comment) => setState(() => _opened = comment);

  void _goBack() {
    final session = CommentsScope.of(context).session;
    if (session.renaming != null) {
      session.stopRenaming();
    } else if (_opened != null) {
      _open(null);
    } else {
      widget.onClose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = CommentsScope.of(context).session;

    return EscapeListener(
      onEscape: _goBack,
      child: FocusScope(
        child: PageStorage(
          bucket: _scrolls,
          child: ListenableBuilder(
            listenable: Listenable.merge([session, session.feed]),
            builder: (context, _) {
              final isRenaming = session.renaming != null;
              final opened = switch (_opened) {
                final seen? => session.feed.withId(seen.id) ?? seen,
                null => null,
              };
              _opened = opened;

              return LocatedPlace(
                anchor: isRenaming ? null : opened?.anchor,
                builder: (context, {required spot, required sight}) =>
                    _PanelCard(
                      opened: opened,
                      isRenaming: isRenaming,
                      filter: _filter,
                      spot: spot,
                      sight: sight,
                      onOpen: _open,
                      onBack: _goBack,
                      onAdd: widget.onAdd,
                      onClose: widget.onClose,
                    ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PanelCard extends StatelessWidget {
  const new({
    required this.opened,
    required this.isRenaming,
    required this.filter,
    required this.spot,
    required this.sight,
    required this.onOpen,
    required this.onBack,
    required this.onAdd,
    required this.onClose,
  });

  final AppComment? opened;
  final bool isRenaming;
  final ValueNotifier<CommentFilter> filter;
  final CardSpot spot;
  final PlaceSight sight;
  final ValueChanged<AppComment?> onOpen;
  final VoidCallback onBack;
  final VoidCallback onAdd;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:strings, :colors) = CommentsScope.of(context);
    final isOnList = !isRenaming && opened == null;

    return DockedCard(
      colors: colors,
      spot: spot,
      child: Column(
        children: [
          CardHeader(
            title: switch (opened) {
              _ when isRenaming => strings.nickname,
              null => strings.comments,
              _ => strings.comment,
            },
            onBack: isOnList ? null : onBack,
            onAdd: isOnList ? onAdd : null,
            onClose: onClose,
          ),
          Expanded(
            child: switch (opened) {
              _ when isRenaming => const _Nickname(),
              null => ValueListenableBuilder(
                valueListenable: filter,
                builder: (context, chosen, _) => CommentList(
                  filter: chosen,
                  onFilter: (next) => filter.value = next,
                  onOpen: onOpen,
                  onAdd: onAdd,
                ),
              ),
              final comment => CommentThread(
                key: ValueKey(comment.id),
                comment: comment,
                sight: sight,
                onDeleted: () => onOpen(null),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _Nickname extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:session, :strings) = CommentsScope.of(context);
    final draft = session.renaming;

    return draft == null
        ? const SizedBox.shrink()
        : SingleChildScrollView(
            padding: const .all(CommentsLook.inset),
            child: WritingBox(
              draft: draft,
              label: strings.nickname,
              isSaving: true,
              isSingleLine: true,
              hasAutofocus: true,
              onSend: () => unawaited(session.rename()),
              onCancel: session.stopRenaming,
            ),
          );
  }
}
