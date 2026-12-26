import 'package:flutter/widgets.dart';

/// Tells the widgets a person can see from those that only arrange them.
extension WidgetKinds on Widget {
  /// Widgets that build another one and draw nothing themselves, by the names
  /// Flutter and the state packages give them.
  static final _passing = RegExp(
    '(Builder|Consumer|Detector|Listener|Provider|Region|SafeArea|Scope'
    r'|Selector|Semantics|Subtree|Theme)$',
  );

  /// What Flutter's own widgets are made of. Only a name tells it from the app
  /// in a build without code lines.
  static final _inner = RegExp(
    r'^(Actions|Animated\w*|DisplayFeatureSubScreen|EditableText|Focus\w*'
    r'|Ink\w*|InputDecorator|Material|ModalBarrier|Overlay|PageStorage'
    r'|Raw\w*|ScrollNotificationObserver|Scrollable|Shortcuts|TickerMode'
    r'|Tooltip|UndoHistory|\w+Transition)$',
  );
  static final _typeArguments = RegExp('<.*');

  /// The class without its type arguments.
  String get className =>
      runtimeType.toString().replaceFirst(_typeArguments, '');

  /// Whether the name could be one that a reader of the app would know.
  bool get isRecognizable =>
      isSeenComponent &&
      !className.startsWith('_') &&
      !_inner.hasMatch(className);

  bool get isSeenComponent =>
      (this is StatelessWidget || this is StatefulWidget) &&
      !_passing.hasMatch(className);

  bool get isSeen =>
      isSeenComponent ||
      this is LeafRenderObjectWidget ||
      this is ColoredBox ||
      this is CustomPaint ||
      this is DecoratedBox ||
      this is PhysicalModel ||
      this is PhysicalShape ||
      this is RichText;
}
