import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/comment_anchor.dart';
import 'package:team_review_kit/src/model/comment_person.dart';
import 'package:team_review_kit/src/model/comments_backend.dart';
import 'package:team_review_kit/src/pick/element_picker.dart';
import 'package:team_review_kit/src/state/comments_session.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';
import 'package:team_review_kit/src/ui/comments_scope.dart';
import 'package:team_review_kit/src/ui/comments_strings.dart';
import 'package:team_review_kit/src/ui/comments_tool.dart';

/// Puts a comment button over the whole app. Create it in the app's own `lib/`,
/// because the file that creates it tells the app's code from its packages'.
class CommentsOverlay extends StatefulWidget {
  const new({
    required this.person,
    required this.backend,
    required this.currentScreen,
    required this.isEnabled,
    required this.child,
    this.onPicked,
    this.appVersion,
    this.device,
    this.colors,
    this.strings = const CommentsStrings(),
    super.key,
  });

  /// Who is signed in. The tool stays hidden while this is null.
  final CommentPerson? person;

  /// Kept by the app and passed in again at each build. A new object starts
  /// the live updates over.
  final CommentsBackend backend;

  /// The route's name or path now. Asked after each frame, so it must be cheap.
  final ValueGetter<String?> currentScreen;

  /// Whether this build has comments at all. Without them only [child] is
  /// built.
  final bool isEnabled;

  /// Told what the person pointed at, as the composer opens.
  final ValueChanged<CommentAnchor>? onPicked;

  /// Stored with each new comment.
  final String? appVersion;
  final String? device;

  /// The app's own colors, passed again when its theme changes. When null, the
  /// tool's own, light or dark as the phone is.
  final CommentsColors? colors;
  final CommentsStrings strings;
  final Widget child;

  @override
  State<CommentsOverlay> createState() => _CommentsOverlayState();
}

class _CommentsOverlayState extends State<CommentsOverlay> {
  /// Marks the app apart from the tool, and keeps the app's state when
  /// [CommentsOverlay.isEnabled] changes.
  final GlobalKey<State<StatefulWidget>> _appKey = GlobalKey();
  final _screen = ValueNotifier<String?>(null);
  CommentsSession? _session;
  bool _isFollowing = false;

  @override
  void initState() {
    super.initState();
    _meetPerson();
  }

  @override
  void didUpdateWidget(CommentsOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _meetPerson(before: oldWidget.person);
  }

  @override
  void dispose() {
    _session?.dispose();
    _screen.dispose();
    super.dispose();
  }

  /// Keeps one session for the person who is signed in, and none otherwise.
  void _meetPerson({CommentPerson? before}) {
    final person = widget.isEnabled ? widget.person : null;
    final kept = _session;
    if (kept != null && kept.person.id == person?.id) {
      kept
        ..appVersion = widget.appVersion
        ..device = widget.device
        ..meet(
          backend: widget.backend,
          signedIn: person!,
          isNewNickname: person.nickname != before?.nickname,
        );

      return;
    }
    kept?.dispose();
    _session = person == null
        ? null
        : CommentsSession(
            backend: widget.backend,
            person: person,
            appVersion: widget.appVersion,
            device: widget.device,
          );
    if (person != null && !_isFollowing) _followScreen();
  }

  /// No widget here is told of a new route, but each one is drawn. This asks
  /// for no frames of its own.
  void _followScreen() {
    _isFollowing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isFollowing = false;
      if (!mounted || _session == null) return;
      _screen.value = widget.currentScreen();
      _followScreen();
    });
  }

  ElementPicker _picker() {
    final app = _appKey.currentContext! as Element;

    return ElementPicker(
      app: app,
      root: app.renderObject! as RenderBox,
      project: .around(widget),
      screen: widget.currentScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = KeyedSubtree(key: _appKey, child: widget.child);
    if (!widget.isEnabled) return app;

    return Stack(
      fit: .expand,
      alignment: .topLeft,
      children: [
        app,
        if (_session case final session?)
          CommentsScope(
            session: session,
            screen: _screen,
            pickerBuilder: _picker,
            strings: widget.strings,
            colors:
                widget.colors ??
                switch (MediaQuery.platformBrightnessOf(context)) {
                  .light => .light,
                  .dark => .dark,
                },
            // The tool is above the app's own overlay, and text fields need
            // one for their handles and menu.
            child: Overlay.wrap(
              key: ObjectKey(session),
              child: CommentsTool(onPicked: widget.onPicked),
            ),
          ),
      ],
    );
  }
}
