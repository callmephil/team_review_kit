import 'dart:developer';

import 'package:flutter/widgets.dart';

typedef CodePlace = ({String file, int line, int column});

/// The app's own code, told apart from Flutter's and its packages' by the
/// folder the comments overlay was written in.
final class CodeProject {
  const new _(this._root);

  static const _sourceFolders = {'lib', 'test', 'integration_test'};

  final String _root;

  /// The project whose code created [widget], or null in a build that keeps no
  /// code lines.
  static CodeProject? around(Widget widget) {
    final path = _pathOf(CreationLocation.of(widget));
    if (path == null) return null;
    final folders = path.split('/')..removeLast();
    final source = folders.lastIndexWhere(_sourceFolders.contains);

    return source < 0 ? null : ._('${folders.take(source).join('/')}/');
  }

  /// Where the app's code created [widget], or null when Flutter or a package
  /// did.
  CodePlace? placeOf(Widget widget) {
    final location = CreationLocation.of(widget);
    final path = _pathOf(location);
    if (location == null || path == null || !path.startsWith(_root)) {
      return null;
    }
    final file = path.substring(_root.length);
    // A package kept inside the project has its own folder there.
    if (!_sourceFolders.any((it) => file.startsWith('$it/'))) return null;

    return (file: file, line: location.line, column: location.column);
  }

  static String? _pathOf(CreationLocation? location) {
    if (location == null) return null;
    final path = Uri.tryParse(location.file)?.path;

    return path == null ? null : Uri.decodeComponent(path);
  }
}
