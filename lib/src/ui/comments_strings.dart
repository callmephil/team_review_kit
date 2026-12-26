import 'package:team_review_kit/src/model/comment_anchor.dart';

/// The words the comments tool shows, which an app can replace with its own.
final class CommentsStrings {
  const new({
    this.addComment = 'Add a comment',
    this.element = 'Element',
    this.area = 'Area',
    this.screen = 'Screen',
    this.cancel = 'Cancel',
    this.elementHint = 'Press an element, slide to adjust, lift to choose.',
    this.areaHint = 'Drag over the area you mean.',
    this.showComments = _showComments,
    this.showFailedComments = 'Show comments. They could not load.',
    this.comments = 'Comments',
    this.comment = 'Comment',
    this.newComment = 'New comment',
    this.commentHint = 'What should change here?',
    this.replyHint = 'Write a reply',
    this.send = 'Send',
    this.sending = 'Sending…',
    this.sendFailed = 'Not sent. Your text is still here.',
    this.save = 'Save',
    this.saving = 'Saving…',
    this.saveFailed = 'Not saved. Your text is still here.',
    this.retry = 'Retry',
    this.tooLong = _tooLong,
    this.discardQuestion = 'Discard this comment?',
    this.discard = 'Discard',
    this.keepWriting = 'Keep writing',
    this.close = 'Close',
    this.back = 'Back',
    this.open = 'Open',
    this.resolved = 'Resolved',
    this.resolvedBy = _resolvedBy,
    this.thisScreen = 'This screen',
    this.allScreens = 'All screens',
    this.loading = 'Loading comments…',
    this.loadFailed = 'The comments could not load.',
    this.updatesStopped =
        'Live updates stopped. Newer comments may be missing.',
    this.noneOpenHere = 'No open comments on this screen.',
    this.noneResolvedHere = 'No resolved comments on this screen.',
    this.noneOpen = 'No open comments in the app.',
    this.noneResolved = 'No resolved comments in the app.',
    this.replies = _replies,
    this.version = _version,
    this.edited = 'Edited',
    this.edit = 'Edit',
    this.delete = 'Delete',
    this.deleting = 'Deleting…',
    this.deleteFailed = 'Not deleted.',
    this.deleteCommentQuestion =
        'Delete this comment? Its replies are deleted too. '
        'They cannot be restored.',
    this.deleteReplyQuestion = 'Delete this reply? It cannot be restored.',
    this.resolve = 'Resolve',
    this.resolving = 'Resolving…',
    this.resolveFailed = 'Not resolved.',
    this.reopen = 'Reopen',
    this.reopening = 'Reopening…',
    this.reopenFailed = 'Not reopened.',
    this.nickname = 'Your nickname',
    this.commentingAs = _commentingAs,
    this.changeNickname = 'Change nickname',
    this.unknownScreen = 'Unknown screen',
    this.wholeScreen = 'Whole screen',
    this.areaIn = _areaIn,
    this.placeOutlined = 'Outlined on the screen.',
    this.placeCovered =
        'On this screen, but at least partly behind this card or the '
        'keyboard.',
    this.placeElsewhere = _placeElsewhere,
    this.placeNotVisible =
        'Not visible on the screen now. It may be scrolled away, covered or '
        'changed.',
    this.commentDeleted = 'This comment was deleted.',
    this.time = _time,
  });

  final String addComment;
  final String element;
  final String area;
  final String screen;
  final String cancel;
  final String elementHint;
  final String areaHint;

  /// Given how many open comments this screen has.
  final String Function(int openHere) showComments;
  final String showFailedComments;
  final String comments;
  final String comment;
  final String newComment;
  final String commentHint;
  final String replyHint;
  final String send;
  final String sending;
  final String sendFailed;
  final String save;
  final String saving;
  final String saveFailed;
  final String retry;

  /// Given how many characters are over the limit.
  final String Function(int over) tooLong;
  final String discardQuestion;
  final String discard;
  final String keepWriting;
  final String close;
  final String back;
  final String open;
  final String resolved;

  /// Given a nickname, or null when the backend does not know it, and a time.
  final String Function(String? nickname, String time) resolvedBy;
  final String thisScreen;
  final String allScreens;
  final String loading;
  final String loadFailed;
  final String updatesStopped;
  final String noneOpenHere;
  final String noneResolvedHere;
  final String noneOpen;
  final String noneResolved;
  final String Function(int count) replies;

  /// Given the app version a comment was written in.
  final String Function(String appVersion) version;
  final String edited;
  final String edit;
  final String delete;
  final String deleting;
  final String deleteFailed;
  final String deleteCommentQuestion;
  final String deleteReplyQuestion;
  final String resolve;
  final String resolving;
  final String resolveFailed;
  final String reopen;
  final String reopening;
  final String reopenFailed;
  final String nickname;
  final String Function(String nickname) commentingAs;
  final String changeNickname;
  final String unknownScreen;
  final String wholeScreen;
  final String Function(String elementName) areaIn;
  final String placeOutlined;
  final String placeCovered;
  final String Function(String screen) placeElsewhere;
  final String placeNotVisible;
  final String commentDeleted;

  /// Both times are in the phone's time zone.
  final String Function(
    DateTime moment, {
    required DateTime now,
    required bool is24Hour,
  })
  time;

  /// Names the place a comment is about.
  String placeOf(CommentAnchor anchor) {
    final name = anchor.elementName;

    return switch (anchor.kind) {
      .screen => wholeScreen,
      .area => name == null ? area : areaIn(name),
      .element => switch (anchor.text) {
        final text? => ['“$text”', ?name].join(' · '),
        null => name ?? element,
      },
    };
  }

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String _showComments(int openHere) => openHere == 0
      ? 'Show comments. None open on this screen.'
      : 'Show comments. $openHere open on this screen.';

  static String _tooLong(int over) =>
      over == 1 ? '1 character too many.' : '$over characters too many.';

  static String _resolvedBy(String? nickname, String time) =>
      nickname == null ? 'Resolved · $time' : 'Resolved by $nickname · $time';

  static String _replies(int count) =>
      count == 1 ? '1 reply' : '$count replies';

  static String _version(String appVersion) => 'Version $appVersion';

  static String _commentingAs(String nickname) => 'Commenting as $nickname';

  static String _areaIn(String elementName) => 'Area in $elementName';

  static String _placeElsewhere(String screen) =>
      'This is on another screen: $screen. Open it to see the place.';

  static String _time(
    DateTime moment, {
    required DateTime now,
    required bool is24Hour,
  }) {
    final minute = moment.minute.toString().padLeft(2, '0');
    final hour = moment.hour % 12 == 0 ? 12 : moment.hour % 12;
    final clock = is24Hour
        ? '${moment.hour.toString().padLeft(2, '0')}:$minute'
        : '$hour:$minute ${moment.hour < 12 ? 'AM' : 'PM'}';
    final day = DateTime(moment.year, moment.month, moment.day);
    if (day == DateTime(now.year, now.month, now.day)) return 'Today $clock';
    final date = '${_months[moment.month - 1]} ${moment.day}';

    return moment.year == now.year
        ? '$date, $clock'
        : '$date, ${moment.year}, $clock';
  }
}
