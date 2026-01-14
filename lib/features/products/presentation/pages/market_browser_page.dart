import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'browser/browser_adapter.dart';
import 'package:sistema_iyh/features/products/presentation/pages/browser/browser_types.dart';
import 'package:sistema_iyh/features/products/presentation/providers/comparison_providers.dart';
import 'package:sistema_iyh/core/services/ai_service.dart';
import 'dart:convert';
import 'package:sistema_iyh/core/theme/app_colors.dart';

class MarketBrowserPage extends ConsumerStatefulWidget {
  final String? initialQuery;
  const MarketBrowserPage({super.key, this.initialQuery});

  @override
  ConsumerState<MarketBrowserPage> createState() => _MarketBrowserPageState();
}

class _MarketBrowserPageState extends ConsumerState<MarketBrowserPage> {
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final BrowserController _browserController = BrowserController();
  
  final List<Map<String, dynamic>> _quickLinks = [
    {
      'name': 'Google',
      'url': 'https://www.google.com/search?q=',
      'icon': Icons.search,
      'color': Colors.blue
    },
    {
      'name': 'Mercado Livre',
      'url': 'https://lista.mercadolivre.com.br/',
      'icon': Icons.shopping_bag,
      'color': Color(0xFFFFE600) // Yellow ML
    },
    {
      'name': 'Shopee',
      'url': 'https://shopee.com.br/search?keyword=',
      'icon': Icons.shopping_cart,
      'color': Color(0xFFEE4D2D) // Orange Shopee
    },
  ];

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialQuery ?? '';
    _urlController.text = _buildSearchUrl(_searchController.text);
  }

  String _buildSearchUrl(String query, {String? platformUrl}) {
    if (query.isEmpty) return platformUrl ?? 'https://www.google.com';
    final baseUrl = platformUrl ?? 'https://www.google.com/search?q=';
    return '$baseUrl${Uri.encodeComponent(query)}';
  }

  void _navigateToPlatform(String platformUrl) {
    final newUrl = _buildSearchUrl(_searchController.text, platformUrl: platformUrl);
    setState(() {
      _urlController.text = newUrl;
    });
  }

  String _cleanHtml(String html) {
    if (html.isEmpty) return "";
    String cleaned = html.trim();
    if (cleaned.startsWith('"') && cleaned.endsWith('"')) {
      try {
        final decoded = jsonDecode(cleaned);
        if (decoded is String) return decoded;
      } catch (_) {}
    }
    return cleaned;
  }

  bool _isAnalyzing = false;

  void _analyzeCurrentPage(String html) async {
    if (_isAnalyzing) return;
    
    setState(() => _isAnalyzing = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('IA analisando preços nesta página...'))
    );

    try {
      final ai = ref.read(aiServiceProvider);
      // Strip junk to save tokens
      String cleanHtml = html;
      if (html.length > 5000) {
        // Use a simpler version of strip junk if we don't have access to the private one easily 
        // or just rely on the AI service to handle it.
        cleanHtml = html.substring(0, html.length > 30000 ? 30000 : html.length);
      }

      final prompt = "Analise este HTML e identifique o produto principal e seu PREÇO. "
          "Retorne APENAS um JSON no formato: {\"produto\": \"nome\", \"preco\": 0.0, \"loja\": \"nome da loja\"}. "
          "Se houver vários, pegue o mais relevante do topo.";
      
      final rawResponse = await ai.askAssistant(prompt, contextData: {'html': cleanHtml});
      final jsonStr = ai.tryExtractJson(rawResponse);
      final data = jsonDecode(jsonStr);

      if (data != null && data['preco'] != null) {
        final item = ComparisonItem(
          platform: data['loja'] ?? 'Desconhecida',
          productName: data['produto'] ?? 'Produto',
          price: double.tryParse(data['preco'].toString()) ?? 0.0,
          url: _urlController.text,
        );
        
        ref.read(comparisonProvider.notifier).addItem(item);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green,
              content: Text('Capturado: ${item.platform} - R\$ ${item.price.toStringAsFixed(2)}'),
              action: SnackBarAction(label: 'VER LISTA', textColor: Colors.white, onPressed: _showComparisonSheet),
            )
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro na análise: $e'))
        );
      }
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  void _showComparisonSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => const _ComparisonSheet(),
    );
  }

  void _onHtmlCaptured(String captured) {
    _analyzeCurrentPage(_cleanHtml(captured));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesquisa de Mercado'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110),
          child: Column(
            children: [
              // Search Input
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  height: 45,
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.withOpacity(0.2)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'O que deseja pesquisar?',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.only(top: 8),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.arrow_forward),
                        onPressed: () => _navigateToPlatform('https://www.google.com/search?q='),
                      ),
                    ),
                    onSubmitted: (val) => _navigateToPlatform('https://www.google.com/search?q='),
                  ),
                ),
              ),
              // Quick Links Bar
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _quickLinks.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final link = _quickLinks[index];
                    final isSelected = _urlController.text.contains(link['url']);
                    
                    return Center(
                      child: ActionChip(
                        avatar: Icon(
                          link['icon'], 
                          size: 14, 
                          color: isSelected ? Colors.white : link['color']
                        ),
                        label: Text(
                          link['name'],
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        backgroundColor: isSelected ? link['color'] : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(color: isSelected ? link['color'] : Colors.grey.shade300),
                        ),
                        onPressed: () => _navigateToPlatform(link['url']),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            key: ValueKey(_urlController.text),
            child: BrowserImplementation(
              initialUrl: _urlController.text,
              showFAB: false, // Hide the overlapping button
              controller: _browserController,
              onHtmlCaptured: _onHtmlCaptured,
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Import button
          _isAnalyzing 
            ? FloatingActionButton(onPressed: null, backgroundColor: Colors.grey.shade300, child: const CircularProgressIndicator(color: Colors.white))
            : FloatingActionButton.extended(
                heroTag: 'import_btn',
                onPressed: () => _browserController.capture?.call(),
                backgroundColor: Colors.green,
                icon: const Icon(Icons.download),
                label: const Text('Analisar Preço'),
              ),
          const SizedBox(height: 12),
          // Compare button
          FloatingActionButton.extended(
            heroTag: 'compare_btn',
            onPressed: _showComparisonSheet,
            backgroundColor: AppColors.primary,
            icon: const Icon(Icons.compare_arrows),
            label: Consumer(
              builder: (context, ref, child) {
                final count = ref.watch(comparisonProvider).length;
                return Text('Comparar ($count)');
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonSheet extends ConsumerWidget {
  const _ComparisonSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(comparisonProvider);
    
    return Container(
      padding: const EdgeInsets.all(20),
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Lista de Comparação', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: 10),
          if (items.isEmpty)
             const Expanded(child: Center(child: Text('Nenhum preço capturado ainda.\nClique no botão de Importar no site para capturar.', textAlign: TextAlign.center)))
          else
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        child: Text(item.platform[0].toUpperCase()),
                      ),
                      title: Text(item.platform, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(item.productName),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('R\$ ${item.price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
                            onPressed: () => ref.read(comparisonProvider.notifier).removeItem(index),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => ref.read(comparisonProvider.notifier).clear(),
                  child: const Text('Limpar Tudo'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: items.length < 2 
                    ? null 
                    : () => _showAiAdvisor(context, ref),
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Recomendar c/ IA'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAiAdvisor(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => _AiAdvisorDialog(items: ref.read(comparisonProvider)),
    );
  }
}

class _AiAdvisorDialog extends StatefulWidget {
  final List<ComparisonItem> items;
  const _AiAdvisorDialog({required this.items});

  @override
  State<_AiAdvisorDialog> createState() => _AiAdvisorDialogState();
}

class _AiAdvisorDialogState extends State<_AiAdvisorDialog> {
  String _advice = "Analisando dados e calculando a melhor oferta...";
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _getAdvice();
  }

  void _getAdvice() async {
    // We need to access the ref, but this is a stateful widget inside a dialog.
    // In a real app we'd pass the provider or use a Consumer.
    // For simplicity, I'll assume we can invoke the service here.
    // (Note: To be fully correct, I should use ConsumerStatefulWidget)
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        if (_loading) {
          _fetchAdvice(ref);
        }
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.auto_awesome, color: Colors.amber),
              SizedBox(width: 8),
              Text('Conselheiro IA'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_loading)
                  const CircularProgressIndicator()
                else
                   Text(_advice, style: const TextStyle(height: 1.5)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar')),
          ],
        );
      }
    );
  }

  bool _fetching = false;
  void _fetchAdvice(WidgetRef ref) async {
    if (_fetching) return;
    _fetching = true;
    
    try {
      final itemsJson = widget.items.map((e) => {
        'loja': e.platform,
        'produto': e.productName,
        'preco': e.price,
      }).toList();

      final prompt = "Você é um assistente de compras inteligente. Analise estas ofertas: ${jsonEncode(itemsJson)}. "
          "Diga qual é a melhor opção baseada no preço. Considere que impostos já estão inclusos. "
          "Dê uma recomendação curta e direta de onde comprar e o porquê (margem de lucro, economia, etc).";

      final response = await ref.read(aiServiceProvider).askAssistant(prompt);
      
      if (mounted) {
        setState(() {
          _advice = response;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _advice = "Erro ao obter recomendação: $e";
          _loading = false;
        });
      }
    }
  }
}
