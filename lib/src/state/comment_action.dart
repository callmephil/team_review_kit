import 'package:flutter/foundation.dart';
import 'package:team_review_kit/src/state/action_status.dart';

/// One thing a person asked the backend for, and how it is going.
final class CommentAction extends ValueNotifier<ActionStatus> {
  new() : super(.idle);

  bool _isDisposed = false;

  /// Calls [onStored] once [work] is stored, if somebody still waits for it.
  /// Asking again while it runs does nothing.
  Future<void> run(AsyncCallback work, {VoidCallback? onStored}) async {
    if (value.isPending) return;
    value = .pending;
    var isStored = true;
    try {
      await work();
    } on Object {
      // Any failure is shown the same way. The backend knows the reason.
      isStored = false;
    }
    if (_isDisposed) return;
    value = isStored ? .idle : .failed;
    if (isStored) onStored?.call();
  }

  /// Clears a failure nobody wants to try again.
  void forget() {
    if (value.isFailed) value = .idle;
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
