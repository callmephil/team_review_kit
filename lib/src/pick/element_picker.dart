import 'dart:collection';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/comment_anchor.dart';
import 'package:team_review_kit/src/model/comment_anchor_kind.dart';
import 'package:team_review_kit/src/pick/code_project.dart';
import 'package:team_review_kit/src/pick/visible_label.dart';
import 'package:team_review_kit/src/pick/widget_kinds.dart';

/// Finds what is at a place of the running app, and where its code is.
final class ElementPicker {
  const new({
    required this._app,
    required this._root,
    required this._project,
    required this._screen,
  });

  static const _keptAncestors = 8;

  /// The element the whole app is under. Nothing outside it is ever picked.
  final Element _app;
  final RenderBox _root;

  /// Null in a release build, which falls back to names, keys and position.
  final CodeProject? _project;
  final String? _screen;

  CommentAnchor elementAt(Offset point) {
    final chain = _chainAt(point);
    final picked =
        _pick(chain) ??
        chain.where((it) => it.widget.isRecognizable).firstOrNull;
    final object = picked?.renderObject;

    return _anchor(
      kind: .element,
      rect: object == null ? _bounds : _rectOf(object).intersect(_bounds),
      chain: chain,
      picked: picked,
      text: object == null ? null : VisibleLabel.of(object, app: _app),
    );
  }

  CommentAnchor area(Rect area) => _holding(area.intersect(_bounds), .area);

  CommentAnchor wholeScreen() => _holding(_bounds, .screen);

  /// Follows the place of [anchor] as the app moves, or null when it cannot be
  /// seen on this screen. What it gives turns null once the place is gone.
  ValueGetter<Rect?>? trace(CommentAnchor anchor) {
    if (anchor.screen != null && anchor.screen != _screen) return null;
    if (anchor.kind.isScreen) return () => _bounds;
    final found = _find(anchor);
    if (found == null) return null;
    if (anchor.kind.isArea && anchor.screenSize == _root.size) {
      return () => _seenRectOf(found) == null ? null : anchor.rect;
    }

    return () => _seenRectOf(found);
  }

  /// The element [anchor] was made from, by key, then code line, then label.
  /// A name decides alone only when no other element has it.
  Element? _find(CommentAnchor anchor) {
    final keyed = <Element>[];
    final placed = <Element>[];
    final labeled = <Element>[];
    final named = <Element>[];
    for (final element in _everyElement()) {
      if (element.widget.className != anchor.elementName) continue;
      final key = _keyOf(element, _chainFrom(element));
      if (key != anchor.elementKey &&
          key != null &&
          anchor.elementKey != null) {
        continue;
      }
      if (key != null && key == anchor.elementKey) keyed.add(element);
      named.add(element);
      if (_isMadeBy(anchor, element)) placed.add(element);
      if (_isLabeled(anchor, element)) labeled.add(element);
    }
    // Several from one line are rows of a list, which only a label tells apart.
    final isRow = placed.length > 1 && anchor.text != null;

    final isOnlyNamed =
        named.length == 1 &&
        anchor.elementKey == null &&
        anchor.text == null &&
        anchor.codeLine == null;

    return _nearest(keyed, anchor) ??
        _nearest(
          isRow ? placed.where((it) => _isLabeled(anchor, it)) : placed,
          anchor,
        ) ??
        _nearest(isOnlyNamed ? named : labeled, anchor);
  }

  bool _isMadeBy(CommentAnchor anchor, Element element) {
    final place = _project?.placeOf(element.widget);

    return place != null &&
        place.file == anchor.codeFile &&
        place.line == anchor.codeLine &&
        place.column == anchor.codeColumn;
  }

  bool _isLabeled(CommentAnchor anchor, Element element) {
    final object = element.renderObject;

    return anchor.text != null &&
        object != null &&
        VisibleLabel.of(object, app: _app) == anchor.text;
  }

  Element? _nearest(Iterable<Element> found, CommentAnchor anchor) {
    Element? nearest;
    var shortest = double.infinity;
    for (final element in found.where(_isSeen)) {
      final center = _seenRectOf(element)?.center;
      if (center == null) continue;
      final distance = (center - anchor.rect.center).distance;
      if (distance >= shortest) continue;
      nearest = element;
      shortest = distance;
    }

    return nearest;
  }

  /// Whether some part of [element] is on top, not under a sheet or a page.
  bool _isSeen(Element element) {
    final rect = _seenRectOf(element);
    if (rect == null) return false;
    final around = rect.deflate(rect.shortestSide / 4);

    return [
      rect.center,
      around.topLeft,
      around.topRight,
      around.bottomLeft,
      around.bottomRight,
    ].any((point) => _chainAt(point).contains(element));
  }

  /// Null when [element] is gone or out of sight.
  Rect? _seenRectOf(Element element) {
    if (!element.mounted) return null;
    final object = element.renderObject;
    if (object == null || !object.attached) return null;
    if (object is RenderBox && !object.hasSize) return null;
    final rect = _rectOf(object).intersect(_bounds);

    return rect.isEmpty ? null : rect;
  }

  Iterable<Element> _everyElement() {
    final all = <Element>[];
    void visit(Element element) {
      all.add(element);
      element.visitChildren(visit);
    }

    _app.visitChildren(visit);

    return all;
  }

  List<Element> _chainFrom(Element innermost) {
    final chain = [innermost];
    if (identical(innermost, _app)) return chain;
    innermost.visitAncestorElements((ancestor) {
      if (identical(ancestor, _app)) return false;
      chain.add(ancestor);

      return true;
    });

    return chain;
  }

  Rect get _bounds => Offset.zero & _root.size;

  CommentAnchor _holding(Rect area, CommentAnchorKind kind) {
    final chain = [
      for (final element in _chainAt(area.center))
        if (_isAround(element, area)) element,
    ];

    return _anchor(kind: kind, rect: area, chain: chain, picked: _pick(chain));
  }

  bool _isAround(Element element, Rect area) {
    final object = element.renderObject;
    if (object == null) return false;
    final rect = _rectOf(object).inflate(0.5);

    return rect.contains(area.topLeft) && rect.contains(area.bottomRight);
  }

  CommentAnchor _anchor({
    required CommentAnchorKind kind,
    required Rect rect,
    required List<Element> chain,
    required Element? picked,
    String? text,
  }) {
    final place = picked == null ? null : _project?.placeOf(picked.widget);

    return .new(
      kind: kind,
      screen: _screen,
      elementName: picked?.widget.className,
      elementKey: picked == null ? null : _keyOf(picked, chain),
      ancestors: picked == null ? const [] : _ancestorsOf(picked, chain),
      text: text,
      rect: rect.rounded,
      screenSize: _root.size,
      codeFile: place?.file,
      codeLine: place?.line,
      codeColumn: place?.column,
    );
  }

  /// The elements at [point], from the innermost one up to the page. What is
  /// above the app's navigator is around every page, so it says nothing.
  List<Element> _chainAt(Offset point) {
    final object = _objectAt(point);
    final innermost = _elementOf(object);
    if (innermost == null) return const [];
    final chain = _chainFrom(innermost);
    final navigator = chain.lastIndexWhere((it) => it.widget is Navigator);

    return navigator < 0 ? chain : chain.sublist(0, navigator);
  }

  RenderObject _objectAt(Offset point) {
    final result = BoxHitTestResult();
    _root.hitTest(result, position: point);
    final touched = result.path
        .map((entry) => entry.target)
        .whereType<RenderObject>()
        .firstOrNull;
    final from = touched ?? _root;

    return _deepestIn(from, point) ?? from;
  }

  /// Goes on below what a touch reaches, to what is only there to look at. The
  /// children a screen reader skips are left out, as they may be hidden.
  RenderObject? _deepestIn(RenderObject parent, Offset point) {
    final children = <RenderObject>[];
    parent.visitChildrenForSemantics(children.add);
    for (final child in children.reversed) {
      final isBox = child is RenderBox;
      if (isBox && !(child.hasSize && _rectOf(child).contains(point))) continue;
      final deepest = _deepestIn(child, point) ?? (isBox ? child : null);
      if (deepest != null) return deepest;
    }

    return null;
  }

  /// Looks from the top, as only a debug build links an object to its element.
  /// An object without one, such as a caret, belongs to the one around it.
  Element? _elementOf(RenderObject object) {
    final elements = Map<RenderObject, Element>.identity();
    final waiting = Queue<Element>()..add(_app);
    while (waiting.isNotEmpty) {
      final element = waiting.removeLast();
      if (element is RenderObjectElement) {
        elements[element.renderObject] = element;
      }
      element.visitChildren(waiting.add);
    }
    RenderObject? around = object;
    while (around != null && !elements.containsKey(around)) {
      around = around.parent;
    }

    return elements[around];
  }

  Rect _rectOf(RenderObject object) => MatrixUtils.transformRect(
    object.getTransformTo(_root),
    object is RenderBox ? Offset.zero & object.size : object.paintBounds,
  );

  /// The nearest part the app wrote, or the app's own widget around it when
  /// that one draws exactly the same thing.
  Element? _pick(List<Element> chain) {
    final own = chain.where(_isOwn);
    final nearest =
        own.where((it) => it.widget.isSeen).firstOrNull ?? own.firstOrNull;
    if (nearest == null) return null;

    return _sharing(
          nearest,
          chain,
        ).where((it) => _isOwn(it) && it.widget.isSeenComponent).lastOrNull ??
        nearest;
  }

  /// [inner] and the elements around it that draw nothing more than it does.
  Iterable<Element> _sharing(Element inner, List<Element> chain) {
    final drawn = inner.renderObject;

    return chain
        .skip(chain.indexOf(inner))
        .takeWhile(
          (it) => identical(it, inner) || identical(it.renderObject, drawn),
        );
  }

  bool _isOwn(Element element) => switch (_project) {
    final project? => project.placeOf(element.widget) != null,
    null => element.widget.isRecognizable,
  };

  String? _keyOf(Element picked, List<Element> chain) {
    final drawn = picked.renderObject;
    final sameThing = chain.where(
      (it) => _isOwn(it) && identical(it.renderObject, drawn),
    );

    return [picked, ...sameThing]
        .map((it) => it.widget.key)
        .whereType<ValueKey<Object?>>()
        .firstOrNull
        ?.value
        ?.toString();
  }

  List<String> _ancestorsOf(Element picked, List<Element> chain) => chain
      .skip(chain.indexOf(picked) + 1)
      .where((it) => _isOwn(it) && it.widget.isSeenComponent)
      .take(_keptAncestors)
      .map((it) => it.widget.className)
      .toList()
      .reversed
      .toList();
}

extension _RectRounded on Rect {
  Rect get rounded =>
      .fromLTWH(left.toTenth, top.toTenth, width.toTenth, height.toTenth);
}

extension _DoubleTenth on double {
  double get toTenth => (this * 10).round() / 10;
}
