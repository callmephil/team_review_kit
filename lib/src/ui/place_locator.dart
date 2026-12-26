import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:team_review_kit/src/model/comment_anchor.dart';
import 'package:team_review_kit/src/pick/element_picker.dart';

/// Where a comment's place is on screen now, or null while it cannot be seen.
final class PlaceLocator extends ValueNotifier<Rect?> {
  new({required this._pickerBuilder, required this._anchor}) : super(null) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isDisposed) return;
      _look();
      _follow();
    });
    _looking = Timer.periodic(_pause, (_) => _look());
  }

  /// Long enough to cost nothing, short enough to feel live.
  static const _pause = Duration(milliseconds: 400);

  final ValueGetter<ElementPicker> _pickerBuilder;
  final CommentAnchor _anchor;
  late final Timer _looking;
  ValueGetter<Rect?>? _place;
  bool _isDisposed = false;

  /// Looks again, since pages, sheets and loaded data come and go.
  void _look() {
    _place = _pickerBuilder().trace(_anchor);
    value = _place?.call();
  }

  /// Moves with a scroll. This asks for no frames of its own.
  void _follow() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_isDisposed) return;
    value = _place?.call();
    _follow();
  });

  @override
  void dispose() {
    _isDisposed = true;
    _looking.cancel();
    super.dispose();
  }
}
