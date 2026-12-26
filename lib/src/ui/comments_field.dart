import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/field_handles.dart';

/// A plain text field that needs no theme of the app's.
class CommentsField extends StatefulWidget {
  const new({
    required this.controller,
    required this.label,
    required this.colors,
    this.hint = '',
    this.isReadOnly = false,
    this.isSingleLine = false,
    this.hasAutofocus = false,
    super.key,
  });

  final TextEditingController controller;

  /// What the field is for, read out to whoever cannot see [hint].
  final String label;
  final String hint;
  final CommentsColors colors;
  final bool isReadOnly;
  final bool isSingleLine;
  final bool hasAutofocus;

  @override
  State<CommentsField> createState() => _CommentsFieldState();
}

class _CommentsFieldState extends State<CommentsField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  static const _mostLines = 5;

  @override
  final GlobalKey<EditableTextState> editableTextKey = GlobalKey();
  final _focus = FocusNode();
  late final _gestures = TextSelectionGestureDetectorBuilder(delegate: this);
  final ValueNotifier<bool> _hasHandles = ValueNotifier(false);

  @override
  bool get forcePressEnabled => true;

  @override
  bool get selectionEnabled => true;

  @override
  void initState() {
    super.initState();
    if (widget.hasAutofocus) {
      // `autofocus` gives way to whatever the app has focused already.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _hasHandles.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onSelection(TextSelection selection, SelectionChangedCause? cause) {
    _hasHandles.value =
        _gestures.shouldShowSelectionHandles &&
        cause != .keyboard &&
        !selection.isCollapsed;
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final style = CommentsLook.text(
      color: colors.ink,
      weight: .w400,
      size: CommentsLook.input,
    );

    return Semantics(
      label: widget.label,
      // The text field hands Escape on to whoever is above it.
      child: Actions(
        actions: {DismissIntent: DoNothingAction()},
        child: _gestures.buildGestureDetector(
          behavior: .translucent,
          child: ListenableBuilder(
            listenable: _focus,
            builder: (context, field) => DecoratedBox(
              decoration: BoxDecoration(
                border: .all(
                  color: _focus.hasFocus ? colors.accent : colors.quietInk,
                ),
                borderRadius: .circular(CommentsLook.smallCorner),
              ),
              child: field,
            ),
            child: Padding(
              padding: const .symmetric(horizontal: 12, vertical: 11),
              child: Stack(
                children: [
                  if (widget.hint.isNotEmpty)
                    _Hint(
                      controller: widget.controller,
                      hint: widget.hint,
                      style: style.copyWith(color: colors.quietInk),
                    ),
                  ValueListenableBuilder(
                    valueListenable: _hasHandles,
                    builder: (context, hasHandles, _) => EditableText(
                      key: editableTextKey,
                      controller: widget.controller,
                      focusNode: _focus,
                      readOnly: widget.isReadOnly,
                      style: style,
                      cursorColor: colors.accent,
                      backgroundCursorColor: colors.quietInk,
                      selectionColor: colors.accent.withValues(alpha: 0.3),
                      selectionControls: FieldHandles(color: colors.accent),
                      showSelectionHandles: hasHandles,
                      onSelectionChanged: _onSelection,
                      contextMenuBuilder: (context, field) =>
                          FieldMenu(field: field, colors: colors),
                      rendererIgnoresPointer: true,
                      minLines: 1,
                      maxLines: widget.isSingleLine ? 1 : _mostLines,
                      textCapitalization: widget.isSingleLine
                          ? .words
                          : .sentences,
                      keyboardAppearance: colors.brightness,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const new({
    required this.controller,
    required this.hint,
    required this.style,
  });

  final TextEditingController controller;
  final String hint;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, typed, words) => Visibility(
        visible: typed.text.isEmpty,
        child: words ?? const SizedBox.shrink(),
      ),
      child: Text(hint, style: style, maxLines: 1, overflow: .ellipsis),
    ),
  );
}
