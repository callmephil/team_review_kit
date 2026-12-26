import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/comment_anchor.dart';
import 'package:team_review_kit/src/model/comment_anchor_kind.dart';
import 'package:team_review_kit/src/pick/element_picker.dart';
import 'package:team_review_kit/src/ui/comments_colors.dart';
import 'package:team_review_kit/src/ui/comments_look.dart';
import 'package:team_review_kit/src/ui/comments_strings.dart';
import 'package:team_review_kit/src/ui/escape_listener.dart';
import 'package:team_review_kit/src/ui/selection_bar.dart';
import 'package:team_review_kit/src/ui/selection_outline.dart';

typedef _Press = ({int pointer, Offset from});

/// Covers the app while a person points at a part of it, so that no touch
/// reaches the app.
class SelectionLayer extends StatefulWidget {
  const new({
    required this.pickerBuilder,
    required this.strings,
    required this.colors,
    required this.onPicked,
    required this.onCancel,
    super.key,
  });

  /// Asked for at each use, as the app may change under the selection.
  final ElementPicker Function() pickerBuilder;
  final CommentsStrings strings;
  final CommentsColors colors;
  final ValueChanged<CommentAnchor> onPicked;
  final VoidCallback onCancel;

  @override
  State<SelectionLayer> createState() => _SelectionLayerState();
}

class _SelectionLayerState extends State<SelectionLayer> {
  static const double _smallestArea = 8;

  final _selection = ValueNotifier<Selection?>(null);
  final ValueNotifier<CommentAnchorKind> _kind = ValueNotifier(.element);
  final _press = ValueNotifier<_Press?>(null);

  @override
  void dispose() {
    _selection.dispose();
    _kind.dispose();
    _press.dispose();
    super.dispose();
  }

  void _choose(CommentAnchorKind kind) {
    if (kind.isScreen) {
      widget.onPicked(widget.pickerBuilder().wholeScreen());

      return;
    }
    _selection.value = null;
    _kind.value = kind;
  }

  void _start(PointerDownEvent event) {
    if (_press.value != null) return;
    _press.value = (pointer: event.pointer, from: event.localPosition);
    _show(event.localPosition);
  }

  void _show(Offset point) {
    if (_kind.value.isElement) {
      final anchor = widget.pickerBuilder().elementAt(point);
      _selection.value = (
        rect: anchor.rect.inflate(SelectionOutline.air),
        name: anchor.elementName,
      );
    } else if (_press.value case final press?) {
      _selection.value = (rect: .fromPoints(press.from, point), name: null);
    }
  }

  /// A finger still down when the layer is canceled keeps sending its events
  /// here, and must no longer pick anything.
  bool _isPressedBy(PointerEvent event) =>
      mounted && event.pointer == _press.value?.pointer;

  void _move(PointerMoveEvent event) {
    if (_isPressedBy(event)) _show(event.localPosition);
  }

  void _finish(PointerUpEvent event) {
    final press = _press.value;
    if (press == null || !_isPressedBy(event)) return;
    final dragged = Rect.fromPoints(press.from, event.localPosition);
    _letGo();
    if (_kind.value.isElement) {
      widget.onPicked(widget.pickerBuilder().elementAt(event.localPosition));
    } else if (dragged.shortestSide >= _smallestArea) {
      widget.onPicked(widget.pickerBuilder().area(dragged));
    }
  }

  void _letGo() {
    _selection.value = null;
    _press.value = null;
  }

  @override
  Widget build(BuildContext context) => EscapeListener(
    onEscape: widget.onCancel,
    child: Stack(
      fit: .expand,
      children: [
        Listener(
          behavior: .opaque,
          onPointerDown: _start,
          onPointerMove: _move,
          onPointerUp: _finish,
          onPointerCancel: (event) {
            if (_isPressedBy(event)) _letGo();
          },
          onPointerHover: (event) {
            if (_kind.value.isElement) _show(event.localPosition);
          },
          child: _OutlineOf(selection: _selection, colors: widget.colors),
        ),
        _HiddenByPress(
          press: _press,
          child: _BarPlace(
            child: ValueListenableBuilder(
              valueListenable: _kind,
              builder: (context, kind, _) => SelectionBar(
                chosen: kind,
                strings: widget.strings,
                colors: widget.colors,
                onChosen: _choose,
                onCancel: widget.onCancel,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Out of the way while pressing, so what is under it can be reached.
class _HiddenByPress extends StatelessWidget {
  const new({required this.press, required this.child});

  final ValueNotifier<_Press?> press;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: press,
    builder: (context, pressed, bar) => IgnorePointer(
      ignoring: pressed != null,
      child: AnimatedOpacity(
        opacity: pressed == null ? 1 : 0,
        duration: CommentsLook.fadeOf(context),
        child: bar,
      ),
    ),
    child: child,
  );
}

class _OutlineOf extends StatelessWidget {
  const new({required this.selection, required this.colors});

  final ValueNotifier<Selection?> selection;
  final CommentsColors colors;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ValueListenableBuilder(
      valueListenable: selection,
      builder: (context, shown, _) => shown == null
          ? const SizedBox.expand()
          : ExcludeSemantics(
              child: SelectionOutline(selection: shown, colors: colors),
            ),
    ),
  );
}

class _BarPlace extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding:
        MediaQuery.paddingOf(context) +
        MediaQuery.viewInsetsOf(context) +
        const .all(CommentsLook.margin),
    child: Align(alignment: .bottomCenter, child: child),
  );
}
