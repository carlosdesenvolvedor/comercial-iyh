import 'package:flutter/material.dart';
import 'browser_types.dart';

// This file is just a stub to satisfy imports.
// The actual implementation is chosen via conditional imports in browser_adapter.dart.

class BrowserImplementation extends StatefulWidget {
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
  State<BrowserImplementation> createState() => _BrowserStubState();
}

class _BrowserStubState extends State<BrowserImplementation> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Platform not supported')),
    );
  }
}
