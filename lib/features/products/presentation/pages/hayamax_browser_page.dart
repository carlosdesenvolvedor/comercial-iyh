import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sistema_iyh/core/services/ai_service.dart';
import 'browser/browser_adapter.dart'; 
import '../providers/comparison_providers.dart';
import 'dart:convert';

class HayamaxBrowserPage extends ConsumerStatefulWidget {
  const HayamaxBrowserPage({super.key});

  @override
  ConsumerState<HayamaxBrowserPage> createState() => _HayamaxBrowserPageState();
}

class _HayamaxBrowserPageState extends ConsumerState<HayamaxBrowserPage> {
  
  String _cleanHtml(String html) {
    if (html.isEmpty) return "";
    String cleaned = html.trim();
    
    // On Mobile, the result is often a JSON-encoded string
    if (cleaned.startsWith('"') && cleaned.endsWith('"')) {
      try {
        final decoded = jsonDecode(cleaned);
        if (decoded is String) return decoded;
      } catch (_) {
        // Fallback to manual unescape
        cleaned = cleaned.substring(1, cleaned.length - 1)
            .replaceAll(r'\"', '"')
            .replaceAll(r'\\', '\\')
            .replaceAll(r'\n', '\n')
            .replaceAll(r'\r', '\r');
      }
    }
    return cleaned;
  }

  /// Reduces HTML size by removing scripts, styles and SVGs to fit more content in AI context
  String _stripJunk(String html) {
    String stripped = html;
    // Simple regex to remove script and style blocks
    stripped = stripped.replaceAll(RegExp(r'<script\b[^>]*>([\s\S]*?)<\/script>'), '');
    stripped = stripped.replaceAll(RegExp(r'<style\b[^>]*>([\s\S]*?)<\/style>'), '');
    stripped = stripped.replaceAll(RegExp(r'<svg\b[^>]*>([\s\S]*?)<\/svg>'), '');
    // Remove comments
    stripped = stripped.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');
    // Compress whitespace
    stripped = stripped.replaceAll(RegExp(r'\s+'), ' ');
    return stripped.trim();
  }

  void _onHtmlCaptured(String captured) async {
    String htmlString = _cleanHtml(captured);
    
    if (htmlString.isEmpty || htmlString == 'null' || htmlString.length < 100) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('HTML insuficiente ou vazio capturado.')));
      return;
    }

    try {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Enviando ${htmlString.length} bytes para análise IA...'))
        );
      }

      String response;
      try {
        response = await ref.read(aiServiceProvider).parseHayamaxHtml(htmlString);
      } catch (e) {
        // RESCUE MODE: Trigger if specialized parser fails (including 404s)
        if (htmlString.length > 500) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Servidor especializado indisponível. IA está tentando extração alternativa...'))
            );
          }
          
          final optimizedHtml = _stripJunk(htmlString);
          final rawResponse = await ref.read(aiServiceProvider).askAssistant(
            "Você é um especialista em extração de dados. Extraia os PRODUTOS deste HTML da Hayamax (provavelmente layout mobile). "
            "Procure por nomes de produtos, códigos, PREÇO (procure por R\$) e marca. "
            "Retorne APENAS um JSON: {\"products\": [{\"codigo\": \"...\", \"nome\": \"...\", \"preco\": 0.0, \"unidade\": \"UN\"}]}. "
            "Se o preço não estiver claro, use 0.0. Se houver vários produtos, liste todos.",
            contextData: {'html_fragments': optimizedHtml.substring(0, optimizedHtml.length > 35000 ? 35000 : optimizedHtml.length)}
          );
          response = ref.read(aiServiceProvider).tryExtractJson(rawResponse);
          
          // Verify if we actually got something
          if (!response.contains('products') || 
              response.contains('"products": []') || 
              response.contains('"products":[]')) {
             throw Exception('IA não conseguiu identificar produtos neste layout. Verifique se você está logado e na página de produtos.');
          }
        } else {
          rethrow;
        }
      }

      if (mounted) {
        Navigator.pop(context, response); 
        // Optional: Also auto-add to comparison if it's a single item or just notify
        _checkAndAddToComparison(response);
      }
    } catch (e) {
      if (mounted) {
        String errorMsg = e.toString();
        if (errorMsg.contains('nenhum produto') || errorMsg.contains('IA não conseguiu')) {
          errorMsg += '\n\nDICA: Você está logado no site? A Hayamax só mostra preços para usuários logados. Se a IA não ver preços, ela não identifica o produto.';
        }
        
        showDialog(
           context: context,
           builder: (context) => AlertDialog(
             title: const Text('Ops! Falha na Importação'),
             content: Text(errorMsg),
             actions: [
               TextButton(
                 onPressed: () => Navigator.pop(context), 
                 child: const Text('Tentar Novamente')
               ),
               TextButton(
                 onPressed: () => Navigator.pop(context), 
                 child: const Text('Fechar')
               ),
             ],
           ),
        );
      }
    }
  }

  void _checkAndAddToComparison(String jsonResponse) {
    try {
      final data = jsonDecode(jsonResponse);
      final products = data['products'] as List?;
      if (products != null && products.isNotEmpty) {
        for (var p in products) {
          ref.read(comparisonProvider.notifier).addItem(ComparisonItem(
            platform: 'Hayamax',
            productName: p['nome'] ?? 'Produto',
            price: double.tryParse(p['preco'].toString()) ?? 0.0,
          ));
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hayamax Browser'),
      ),
      // Delegate to the platform-specific implementation
      body: Column(
        children: [
          Container(
            color: Colors.amber.shade100,
            padding: const EdgeInsets.all(8),
            child: const Row(
              children: [
                Icon(Icons.lock, color: Colors.amber, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'DICA: Faça LOGIN no site para que os preços apareçam. Sem preços, a IA não consegue importar os produtos.',
                    style: TextStyle(fontSize: 12, color: Colors.brown, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: BrowserImplementation(
              initialUrl: 'https://loja.hayamax.com.br',
              // userAgent: "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36", // Force Desktop UA
              onHtmlCaptured: _onHtmlCaptured,
            ),
          ),
        ],
      ),
    );
  }
}
