import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class KeyboardVisibilityListener extends StatefulWidget {
  final Widget child;
  final Function onKeyboardShown;
  final Function onKeyboardHidden;

  KeyboardVisibilityListener({
    required this.child,
    required this.onKeyboardShown,
    required this.onKeyboardHidden,
  });

  @override
  _KeyboardVisibilityListenerState createState() =>
      _KeyboardVisibilityListenerState();
}

class _KeyboardVisibilityListenerState extends State<KeyboardVisibilityListener> {
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();

    // Add listener for the keyboard visibility
    _focusNode.addListener(_keyboardVisibilityListener);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_keyboardVisibilityListener);
    _focusNode.dispose();
    super.dispose();
  }

  void _keyboardVisibilityListener() {
    if (_focusNode.hasFocus) {
      widget.onKeyboardShown(); // Call function when keyboard appears
    } else {
      widget.onKeyboardHidden(); // Call function when keyboard hides
    }
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      child: widget.child,
    );
  }
}
