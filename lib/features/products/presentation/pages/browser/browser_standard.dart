import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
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
  State<BrowserImplementation> createState() => _BrowserStandardState();
}

class _BrowserStandardState extends State<BrowserImplementation> {
  late final WebViewController _controller;
  bool _isLoading = true;
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();

    if (!kIsWeb) {
      _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      _controller.setBackgroundColor(const Color(0x00000000));
      if (widget.userAgent != null) {
        _controller.setUserAgent(widget.userAgent!);
      }
      _controller.setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) => setState(() => _progress = p / 100),
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),
          onWebResourceError: (error) => print('Web Error: ${error.description}'),
        ),
      );
    } else {
      // Web specific setup (minimal)
      setState(() => _isLoading = false);
    }
    
    if (widget.controller != null) {
      widget.controller!.capture = _capture;
    }
    
    _controller.loadRequest(Uri.parse(widget.initialUrl));
  }

  @override
  void didUpdateWidget(covariant BrowserImplementation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialUrl != widget.initialUrl) {
      _controller.loadRequest(Uri.parse(widget.initialUrl));
    }
  }

  Future<void> _capture() async {
    try {
      if (kIsWeb) {
        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('Tentando capturar... (Alerta de CORS pode ocorrer)')),
        );
        // On Web this will likely fail for cross-origin sites
         throw Exception("Navegadores Web bloqueiam leitura de sites externos (CORS). Use o App Desktop/Android ou a opção de Link.");
      }

      final result = await _controller.runJavaScriptReturningResult("document.documentElement.outerHTML");
      widget.onHtmlCaptured(result.toString());
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading && !kIsWeb)
            LinearProgressIndicator(value: _progress, color: Colors.green),
        ],
      ),
      floatingActionButton: widget.showFAB ? FloatingActionButton.extended(
        onPressed: _capture,
        icon: const Icon(Icons.download),
        label: const Text('Importar Produtos'),
        backgroundColor: Colors.green,
      ) : null,
    );
  }
}
