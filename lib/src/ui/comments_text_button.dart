import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/ui/button_tone.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_tap.dart';

class CommentsTextButton extends StatelessWidget {
  const new({
    required this.label,
    required this.colors,
    required this.onPressed,
    this.tone = .plain,
    super.key,
  });

  final String label;
  final CommentsColors colors;
  final ButtonTone tone;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final isOn = onPressed != null;
    final color = switch (tone) {
      _ when !isOn => colors.quietInk,
      .filled => colors.accentInk,
      .plain => colors.accent,
      .danger => colors.danger,
    };

    return CommentsTap(
      colors: colors,
      onPressed: onPressed,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: switch (tone) {
            .filled => isOn ? colors.accent : colors.line,
            .plain || .danger => null,
          },
          borderRadius: .circular(CommentsLook.smallCorner),
        ),
        child: Padding(
          // Bare words line up with the text above them.
          padding: .symmetric(
            horizontal: tone == .filled ? CommentsLook.margin : 0,
            vertical: CommentsLook.gap,
          ),
          child: Align(
            alignment: tone == .filled ? .center : .centerLeft,
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              textAlign: .center,
              style: CommentsLook.text(
                color: tone == .filled && !isOn ? colors.ink : color,
                weight: .w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
