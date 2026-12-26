import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/app_comment.dart';
import 'package:team_review_kit/src/ui/by_line.dart';
import 'package:team_review_kit/src/ui/comment_status.dart';
import 'package:team_review_kit/src/ui/comments_choice.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_message.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';
import 'package:team_review_kit/src/ui/comments_tap.dart';
import 'package:team_review_kit/src/ui/comments_text_button.dart';
import 'package:team_review_kit/src/ui/feed_notice.dart';

typedef CommentFilter = ({bool isResolved, bool isEverywhere});

/// Open or resolved comments, of this screen or of the whole app with this
/// screen first.
class CommentList extends StatelessWidget {
  const new({
    required this.filter,
    required this.onFilter,
    required this.onOpen,
    required this.onAdd,
    super.key,
  });

  final CommentFilter filter;
  final ValueChanged<CommentFilter> onFilter;
  final ValueChanged<AppComment> onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scope = CommentsScope.of(context);
    final feed = scope.session.feed;

    return ValueListenableBuilder(
      valueListenable: scope.screen,
      builder: (context, screen, _) {
        final shown = feed.comments?.shownBy(filter, screen: screen);

        return CustomScrollView(
          key: const PageStorageKey('comments'),
          slivers: [
            const SliverToBoxAdapter(child: _Person()),
            SliverToBoxAdapter(
              child: _Filters(filter: filter, onFilter: onFilter),
            ),
            const SliverToBoxAdapter(child: FeedNotice()),
            if (shown == null)
              if (feed.hasFailed)
                const SliverToBoxAdapter()
              else
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const .all(CommentsLook.inset),
                    child: CommentsMessage(scope.strings.loading),
                  ),
                )
            else if (shown.isEmpty)
              SliverToBoxAdapter(
                child: _Nothing(filter: filter, onAdd: onAdd),
              )
            else
              SliverList.builder(
                itemCount: shown.length,
                itemBuilder: (context, index) {
                  final comment = shown[index];
                  final here = comment.anchor.screen;
                  final before = index == 0
                      ? null
                      : shown.elementAtOrNull(index - 1);
                  final isFirst =
                      before == null || before.anchor.screen != here;

                  return Column(
                    key: ValueKey(comment.id),
                    crossAxisAlignment: .stretch,
                    children: [
                      if (filter.isEverywhere && isFirst)
                        _ScreenName(here ?? scope.strings.unknownScreen),
                      _CommentRow(
                        comment: comment,
                        onPressed: () => onOpen(comment),
                      ),
                    ],
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

extension _Filtered on List<AppComment> {
  /// Keeps the newest first inside each screen, and the current screen first.
  List<AppComment> shownBy(CommentFilter filter, {required String? screen}) {
    final kept = where((it) => it.isResolved == filter.isResolved);
    final here = kept.where((it) => it.anchor.screen == screen);
    if (!filter.isEverywhere) return [...here];
    final elsewhere = <String?, List<AppComment>>{};
    for (final comment in kept) {
      if (comment.anchor.screen == screen) continue;
      elsewhere.putIfAbsent(comment.anchor.screen, () => []).add(comment);
    }

    return [...here, for (final group in elsewhere.values) ...group];
  }
}

class _Person extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:session, :strings, :colors) = CommentsScope.of(
      context,
    );

    return Padding(
      padding: const .symmetric(horizontal: CommentsLook.inset),
      child: Wrap(
        spacing: CommentsLook.margin,
        crossAxisAlignment: .center,
        children: [
          ListenableBuilder(
            listenable: session,
            builder: (context, _) => Text(
              strings.commentingAs(session.person.nickname),
              style: CommentsLook.text(color: colors.quietInk, weight: .w400),
            ),
          ),
          CommentsTextButton(
            label: strings.changeNickname,
            colors: colors,
            onPressed: session.startRenaming,
          ),
        ],
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const new({required this.filter, required this.onFilter});

  final CommentFilter filter;
  final ValueChanged<CommentFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    final strings = CommentsScope.of(context).strings;
    final (:isResolved, :isEverywhere) = filter;

    return Padding(
      padding: const .symmetric(horizontal: CommentsLook.inset),
      child: Column(
        spacing: CommentsLook.gap,
        children: [
          _Pair(
            first: strings.thisScreen,
            second: strings.allScreens,
            isSecond: isEverywhere,
            onChosen: (isSecond) =>
                onFilter((isResolved: isResolved, isEverywhere: isSecond)),
          ),
          _Pair(
            first: strings.open,
            second: strings.resolved,
            isSecond: isResolved,
            onChosen: (isSecond) =>
                onFilter((isResolved: isSecond, isEverywhere: isEverywhere)),
          ),
          const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class _Pair extends StatelessWidget {
  const new({
    required this.first,
    required this.second,
    required this.isSecond,
    required this.onChosen,
  });

  final String first;
  final String second;
  final bool isSecond;
  final ValueChanged<bool> onChosen;

  @override
  Widget build(BuildContext context) {
    final colors = CommentsScope.of(context).colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: .all(color: colors.line),
        borderRadius: .circular(CommentsLook.smallCorner),
      ),
      child: Row(
        children: [
          for (final isThis in const [false, true])
            Expanded(
              child: CommentsChoice(
                label: isThis ? second : first,
                isChosen: isThis == isSecond,
                colors: colors,
                onPressed: () => onChosen(isThis),
              ),
            ),
        ],
      ),
    );
  }
}

class _Nothing extends StatelessWidget {
  const new({required this.filter, required this.onAdd});

  final CommentFilter filter;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:strings, :colors) = CommentsScope.of(context);

    return Padding(
      padding: const .all(CommentsLook.inset),
      child: Column(
        children: [
          CommentsMessage(switch (filter) {
            (isResolved: false, isEverywhere: false) => strings.noneOpenHere,
            (isResolved: true, isEverywhere: false) => strings.noneResolvedHere,
            (isResolved: false, isEverywhere: true) => strings.noneOpen,
            (isResolved: true, isEverywhere: true) => strings.noneResolved,
          }),
          if (!filter.isResolved)
            CommentsTextButton(
              label: strings.addComment,
              colors: colors,
              tone: .filled,
              onPressed: onAdd,
            ),
        ],
      ),
    );
  }
}

class _ScreenName extends StatelessWidget {
  const new(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const .fromLTRB(16, 12, 16, 4),
      child: Text(
        name,
        style: CommentsLook.text(
          color: CommentsScope.of(context).colors.quietInk,
          weight: .w700,
          size: CommentsLook.small,
        ),
      ),
    ),
  );
}

class _CommentRow extends StatelessWidget {
  const new({required this.comment, required this.onPressed});

  static const _mostLines = 3;

  final AppComment comment;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:strings, :colors) = CommentsScope.of(context);
    final replies = comment.replies.length;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: CommentsTap(
        colors: colors,
        onPressed: onPressed,
        child: Padding(
          padding: const .symmetric(
            horizontal: CommentsLook.inset,
            vertical: 12,
          ),
          child: Column(
            crossAxisAlignment: .stretch,
            spacing: 4,
            children: [
              ByLine(
                author: comment.author,
                createdAt: comment.createdAt,
                isEdited: comment.updatedAt != null,
                appVersion: comment.appVersion,
              ),
              Text(
                comment.body,
                maxLines: _mostLines,
                overflow: .ellipsis,
                style: CommentsLook.text(color: colors.ink, weight: .w400),
              ),
              Text(
                strings.placeOf(comment.anchor),
                maxLines: 1,
                overflow: .ellipsis,
                style: CommentsLook.text(
                  color: colors.accent,
                  size: CommentsLook.small,
                ),
              ),
              Wrap(
                spacing: CommentsLook.margin,
                children: [
                  CommentStatus(comment: comment),
                  if (replies > 0)
                    Text(
                      strings.replies(replies),
                      style: CommentsLook.text(
                        color: colors.quietInk,
                        size: CommentsLook.small,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
