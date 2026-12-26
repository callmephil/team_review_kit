import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Hears the Escape key wherever the focus is, and keeps it from the app.
class EscapeListener extends StatefulWidget {
  const new({required this.onEscape, required this.child, super.key});

  final VoidCallback onEscape;
  final Widget child;

  @override
  State<EscapeListener> createState() => _EscapeListenerState();
}

class _EscapeListenerState extends State<EscapeListener> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_isEscape);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_isEscape);
    super.dispose();
  }

  bool _isEscape(KeyEvent event) {
    if (event.logicalKey != .escape) return false;
    if (event is KeyDownEvent) widget.onEscape();

    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
