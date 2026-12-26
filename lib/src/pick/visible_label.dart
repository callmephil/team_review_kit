import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Reads the words an element shows, and never what a person typed.
abstract final class VisibleLabel {
  static const _longest = 80;

  /// Icon fonts draw with these characters, which mean nothing as text.
  static final _iconCharacters = RegExp(
    '[\u{E000}-\u{F8FF}\u{F0000}-\u{10FFFF}]',
    unicode: true,
  );
  static final _spaces = RegExp(r'\s+');

  static String? of(RenderObject object, {required Element app}) {
    final words = <String>[];
    _read(object, words);
    if (words.isEmpty) return null;
    final typed = _typedIn(app);
    final label = words
        .map((it) => it.replaceAll(_iconCharacters, ''))
        .map((it) => it.replaceAll(_spaces, ' ').trim())
        .where((it) => it.isNotEmpty && !typed.any(it.isRepeating))
        .join(' · ');
    if (label.isEmpty) return null;
    final characters = label.characters;

    return characters.length <= _longest
        ? label
        : '${characters.take(_longest - 1)}…';
  }

  static void _read(RenderObject object, List<String> words) {
    if (object is RenderEditable) return;
    if (object is RenderSemanticsAnnotations) {
      final label = object.properties.label;
      if (label != null && label.isNotEmpty) {
        words.add(label);

        return;
      }
    }
    if (object is RenderParagraph) {
      words.add(object.text.toPlainText(includePlaceholders: false));
    }
    object.visitChildrenForSemantics((child) => _read(child, words));
  }

  /// What the fields on screen hold, since an app may show it again outside
  /// the field, as a code entry does with each digit.
  static List<String> _typedIn(Element app) {
    final typed = <String>[];
    void visit(Element element) {
      if (element.widget case EditableText(:final controller)) {
        final held = controller.text.trim();
        if (held.isNotEmpty) typed.add(held);
      }
      element.visitChildren(visit);
    }

    visit(app);

    return typed;
  }
}

extension _StringRepeating on String {
  /// A shorter entry would match by chance inside an ordinary label.
  static const _shortestEcho = 3;

  bool isRepeating(String typed) =>
      typed.contains(this) ||
      (typed.length >= _shortestEcho && contains(typed));
}
