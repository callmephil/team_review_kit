import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_text_button.dart';

/// Round handles at both ends of the selected text.
class FieldHandles extends TextSelectionControls
    with TextSelectionHandleControls {
  new({required this.color});

  static const _size = 16.0;

  final Color color;

  @override
  Size getHandleSize(double textLineHeight) => const .square(_size);

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) =>
      switch (type) {
        .left => const .new(_size, 0),
        .right => .zero,
        .collapsed => const .new(_size / 2, 0),
      };

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    const round = Radius.circular(_size / 2);

    return SizedBox.square(
      dimension: _size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          // The square corner points at the text.
          borderRadius: .only(
            topLeft: type == .right ? .zero : round,
            topRight: type == .left ? .zero : round,
            bottomLeft: round,
            bottomRight: round,
          ),
        ),
      ),
    );
  }
}

/// Cut, copy, paste and select all: the phone's own menu where it has one.
class FieldMenu extends StatelessWidget {
  const new({required this.field, required this.colors, super.key});

  static const _gap = 8.0;

  final EditableTextState field;
  final CommentsColors colors;

  static String? _labelOf(
    ContextMenuButtonItem item,
    WidgetsLocalizations words,
  ) => switch (item.kind) {
    .cut => words.cutButtonLabel,
    .copy => words.copyButtonLabel,
    .paste => words.pasteButtonLabel,
    .selectAll => words.selectAllButtonLabel,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    if (SystemContextMenu.isSupportedByField(field)) {
      return SystemContextMenu.editableText(editableTextState: field);
    }
    final words = WidgetsLocalizations.of(context);
    final anchors = field.contextMenuAnchors;

    return CustomSingleChildLayout(
      delegate: TextSelectionToolbarLayoutDelegate(
        anchorAbove: anchors.primaryAnchor - const Offset(0, _gap),
        anchorBelow:
            (anchors.secondaryAnchor ?? anchors.primaryAnchor) +
            const Offset(0, _gap * 3),
      ),
      child: DecoratedBox(
        decoration: colors.raised(CommentsLook.smallCorner),
        child: Padding(
          padding: const .symmetric(horizontal: CommentsLook.margin),
          child: Wrap(
            spacing: CommentsLook.buttonGap,
            children: [
              for (final item in field.contextMenuButtonItems)
                if (_labelOf(item, words) case final label?)
                  CommentsTextButton(
                    label: label,
                    colors: colors,
                    onPressed: item.onPressed,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
