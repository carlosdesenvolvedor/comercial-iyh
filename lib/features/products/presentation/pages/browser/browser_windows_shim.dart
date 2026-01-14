import 'dart:io';
import 'package:flutter/material.dart';
import 'browser_standard.dart' as standard;
import 'browser_windows.dart' as windows;
import 'browser_types.dart';

class BrowserImplementation extends StatelessWidget {
  final String initialUrl;
  final String? userAgent;
  final bool showFAB;
  final BrowserController? controller;
  final Function(String) onHtmlCaptured;

  const BrowserImplementation({
    Key? key,
    required this.initialUrl,
    this.userAgent,
    this.showFAB = true,
    this.controller,
    required this.onHtmlCaptured,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (Platform.isWindows) {
      return windows.BrowserImplementation(
        initialUrl: initialUrl, 
        userAgent: userAgent,
        showFAB: showFAB,
        controller: controller,
        onHtmlCaptured: onHtmlCaptured
      );
    }
    return standard.BrowserImplementation(
      initialUrl: initialUrl, 
      userAgent: userAgent,
      showFAB: showFAB,
      controller: controller,
      onHtmlCaptured: onHtmlCaptured
    );
  }
}
