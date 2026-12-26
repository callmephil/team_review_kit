import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';

/// A control of the tool: named, big enough for a finger, and reachable from a
/// keyboard. It is off while [onPressed] is null.
class CommentsTap extends StatefulWidget {
  const new({
    required this.colors,
    required this.onPressed,
    required this.child,
    this.label,
    this.isSelected,
    super.key,
  });

  final CommentsColors colors;
  final VoidCallback? onPressed;

  /// Read out in place of the words in [child].
  final String? label;
  final bool? isSelected;
  final Widget child;

  @override
  State<CommentsTap> createState() => _CommentsTapState();
}

class _CommentsTapState extends State<CommentsTap> {
  bool _isRinged = false;

  @override
  Widget build(BuildContext context) {
    final isOn = widget.onPressed != null;

    return Semantics(
      button: true,
      container: true,
      enabled: isOn,
      selected: widget.isSelected,
      label: widget.label,
      child: FocusableActionDetector(
        enabled: isOn,
        mouseCursor: isOn ? SystemMouseCursors.click : .defer,
        onShowFocusHighlight: (isShown) => setState(() => _isRinged = isShown),
        actions: {ActivateIntent: _PressAction(widget.onPressed)},
        child: GestureDetector(
          behavior: .opaque,
          onTap: widget.onPressed,
          child: DecoratedBox(
            position: .foreground,
            decoration: BoxDecoration(
              border: _isRinged
                  ? .all(color: widget.colors.ink, width: 2)
                  : null,
              borderRadius: .circular(CommentsLook.smallCorner),
            ),
            child: ConstrainedBox(
              constraints: const .new(
                minWidth: CommentsLook.target,
                minHeight: CommentsLook.target,
              ),
              child: ExcludeSemantics(
                excluding: widget.label != null,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PressAction extends Action<ActivateIntent> {
  new(this._onPressed);

  final VoidCallback? _onPressed;

  @override
  void invoke(ActivateIntent intent) => _onPressed?.call();
}
