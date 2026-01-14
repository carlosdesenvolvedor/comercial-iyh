import 'package:flutter/material.dart';
import 'package:webview_windows/webview_windows.dart';
import 'browser_types.dart';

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
  State<BrowserImplementation> createState() => _BrowserWindowsState();
}

class _BrowserWindowsState extends State<BrowserImplementation> {
  final _controller = WebviewController();
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initWebview();
    if (widget.controller != null) {
      widget.controller!.capture = _capture;
    }
  }

  Future<void> _initWebview() async {
    try {
      await _controller.initialize();
      if (widget.userAgent != null) {
        // webview_windows doesn't have a direct setUserAgent in all versions, 
        // but we keep the logic here for consistency if they update.
      }
      await _controller.loadUrl(widget.initialUrl);
      if (mounted) {
        setState(() => _isInitialized = true);
      }
    } catch (e) {
      print("Error initializing Windows Webview: $e");
    }
  }

  @override
  void didUpdateWidget(covariant BrowserImplementation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialUrl != widget.initialUrl) {
       _controller.loadUrl(widget.initialUrl);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    // Windows webview often returns the value directly
    try {
      final result = await _controller.executeScript("document.documentElement.outerHTML");
      // Result might be a string
      if (result != null) {
        widget.onHtmlCaptured(result.toString());
      }
    } catch (e) {
      print("Error scraping Windows: $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao capturar (Windows): $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    
    return Scaffold(
      body: Webview(_controller),
      floatingActionButton: widget.showFAB ? FloatingActionButton.extended(
        onPressed: _capture,
        icon: const Icon(Icons.download),
        label: const Text('Importar Produtos'),
        backgroundColor: Colors.green,
      ) : null,
    );
  }
}
