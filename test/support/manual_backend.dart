import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:team_review_kit/team_review_kit.dart';

/// Hands each stream to the test, to break it when it likes.
final class ManualBackend implements CommentsBackend {
  const new(this._streams);

  final List<StreamController<List<AppComment>>> _streams;

  @override
  Stream<List<AppComment>> watch() {
    final controller = StreamController<List<AppComment>>();
    addTearDown(() => unawaited(controller.close()));
    _streams.add(controller);

    return controller.stream;
  }

  @override
  Never noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}
