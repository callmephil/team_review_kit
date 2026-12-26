import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_message.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';
import 'package:team_review_kit/src/ui/comments_text_button.dart';

/// Says that the live updates stopped, and starts them again.
class FeedNotice extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final CommentsScope(:session, :strings, :colors) = CommentsScope.of(
      context,
    );
    final feed = session.feed;

    return ListenableBuilder(
      listenable: feed,
      builder: (context, _) => feed.hasFailed
          ? Padding(
              padding: const .symmetric(horizontal: CommentsLook.inset),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  CommentsMessage(
                    feed.comments == null
                        ? strings.loadFailed
                        : strings.updatesStopped,
                    isError: true,
                  ),
                  CommentsTextButton(
                    label: strings.retry,
                    colors: colors,
                    tone: .filled,
                    onPressed: feed.retry,
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
