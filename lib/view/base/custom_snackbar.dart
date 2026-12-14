import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sixvalley_vendor_app/helper/navigator_service.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';

OverlayEntry? _currentTopSnackBar;
Timer? _topSnackBarTimer;

void showCustomSnackBar(String? message, BuildContext? context, {bool isError = true, bool isToaster = false}) {
  if(message == null || message.isEmpty) {
    return;
  }
  if(isToaster){
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.TOP,
        timeInSecForIosWeb: 1,
        backgroundColor: isError ? Colors.red : Colors.green,
        textColor: Colors.white,
        fontSize: 16.0
    );
  }else{
    _showTopSnackBar(message, context, isError: isError);
  }

}

/// Shows an alert message at the top of the screen (above all routes).
void _showTopSnackBar(String message, BuildContext? context, {bool isError = true}) {
  OverlayState? overlay = navigatorKey.currentState?.overlay;
  if (overlay == null && context != null) {
    overlay = Overlay.maybeOf(context, rootOverlay: true);
  }
  if (overlay == null) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP,
      backgroundColor: isError ? Colors.red : Colors.green,
      textColor: Colors.white,
    );
    return;
  }

  _topSnackBarTimer?.cancel();
  _currentTopSnackBar?.remove();
  _currentTopSnackBar = null;

  late OverlayEntry entry;
  entry = OverlayEntry(builder: (overlayContext) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: _TopSnackBar(
          message: message,
          isError: isError,
          onDismiss: () {
            if (_currentTopSnackBar == entry) {
              _topSnackBarTimer?.cancel();
              entry.remove();
              _currentTopSnackBar = null;
            }
          },
        ),
      ),
    );
  });
  _currentTopSnackBar = entry;
  overlay.insert(entry);
  _topSnackBarTimer = Timer(const Duration(seconds: 3), () {
    if (_currentTopSnackBar == entry) {
      entry.remove();
      _currentTopSnackBar = null;
    }
  });
}

class _TopSnackBar extends StatefulWidget {
  final String message;
  final bool isError;
  final VoidCallback onDismiss;
  const _TopSnackBar({required this.message, required this.isError, required this.onDismiss});

  @override
  State<_TopSnackBar> createState() => _TopSnackBarState();
}

class _TopSnackBarState extends State<_TopSnackBar> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 250))..forward();
  late final Animation<Offset> _offset =
      Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _offset,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(8),
          color: widget.isError ? Colors.red : Colors.green,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: widget.onDismiss,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(children: [
                Icon(widget.isError ? Icons.error_outline : Icons.check_circle_outline, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(widget.message, style: robotoRegular.copyWith(color: Colors.white))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
