
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:sistema_iyh/core/services/ai_service.dart';
import 'package:sistema_iyh/core/theme/app_colors.dart';
import 'package:sistema_iyh/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sistema_iyh/features/products/presentation/providers/product_providers.dart';
import 'package:sistema_iyh/features/contracts/presentation/providers/contract_providers.dart';
import 'package:sistema_iyh/features/products/domain/entities/product.dart';
import 'package:sistema_iyh/features/contracts/domain/entities/contract_entity.dart';
import 'package:sistema_iyh/features/orders/domain/entities/order_entity.dart';
import 'package:sistema_iyh/features/orders/presentation/providers/order_providers.dart';
import 'package:sistema_iyh/features/quotes/domain/entities/quote.dart';
import 'package:sistema_iyh/features/quotes/presentation/providers/quote_providers.dart';
import 'package:sistema_iyh/features/clients/domain/entities/client.dart';
import 'package:sistema_iyh/features/clients/presentation/providers/client_providers.dart';

class AiPurchasesPage extends ConsumerStatefulWidget {
  const AiPurchasesPage({super.key});

  @override
  ConsumerState<AiPurchasesPage> createState() => _AiPurchasesPageState();
}

class _AiPurchasesPageState extends ConsumerState<AiPurchasesPage> {
  final TextEditingController _queryController = TextEditingController();
  final List<Message> _messages = [];
  bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Inteligência de Compras & BI',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Analise o mercado, PDFs e tire dúvidas com sua IA assistente.',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _uploadPdf,
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Analisar PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigoAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Chat Area
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  children: [
                    // Messages
                    Expanded(
                      child: _messages.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(16),
                              itemCount: _messages.length,
                              itemBuilder: (context, index) {
                                final msg = _messages[index];
                                return _buildMessageBubble(msg);
                              },
                            ),
                    ),
                    if (_isLoading)
                       const Padding(
                         padding: EdgeInsets.all(8.0),
                         child: LinearProgressIndicator(),
                       ),

                    // Input
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _queryController,
                              decoration: const InputDecoration(
                                hintText: 'Pergunte sobre tendências, reposição ou análise...',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 16),
                              ),
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                          const SizedBox(width: 16),
                          IconButton.filled(
                            onPressed: _isLoading ? null : _sendMessage,
                            icon: const Icon(Icons.send),
                            style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    
                    // Quick Prompts - Hide if keyboard is open to avoid overflow
                    if (MediaQuery.of(context).viewInsets.bottom == 0)
                      Container(
                        height: 50,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _buildQuickPromptChip('Analisar vendas da semana'),
                            const SizedBox(width: 8),
                            _buildQuickPromptChip('Sugestão de reposição'),
                            const SizedBox(width: 8),
                            _buildQuickPromptChip('Tendência de mercado para cordas'),
                          ],
                        ),
                      ),
                   ],
                 ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.auto_awesome, size: 64, color: AppColors.primary.withOpacity(0.5)),
            const SizedBox(height: 16),
            const Text(
              'Olá! Sou sua assistente de compras.',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Posso ajudar com análises de estoque, tendências e sugestões.', 
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey)
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(Message msg) {
    final isUser = msg.isUser;
    final isSystem = msg.isSystem; // For "Uploading..." messages
    
    if (isSystem) {
       return Align(
         alignment: Alignment.center,
         child: Container(
           margin: const EdgeInsets.symmetric(vertical: 8),
           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
           decoration: BoxDecoration(
             color: Colors.yellow[100],
             borderRadius: BorderRadius.circular(12),
           ),
           child: Text(msg.text, style: TextStyle(fontSize: 12, color: Colors.brown[800])),
         ),
       );
    }

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : (Theme.of(context).brightness == Brightness.dark ? Colors.grey[800] : Colors.grey[200]),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: isUser ? const Radius.circular(12) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(12),
          ),
        ),
        child: Text(
          msg.text,
          style: TextStyle(color: isUser ? Colors.white : null),
        ),
      ),
    );
  }

  Widget _buildQuickPromptChip(String text) {
    return ActionChip(
      label: Text(text),
      onPressed: () {
        _queryController.text = text;
        _sendMessage();
      },
      avatar: const Icon(Icons.flash_on, size: 16, color: Colors.orange),
    );
  }

  Future<void> _sendMessage() async {
    final text = _queryController.text.trim();
    if (text.isEmpty) return;
    
    _queryController.clear();
    setState(() {
      _messages.add(Message(text: text, isUser: true));
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      setState(() {
        _isLoading = true;
        _messages.add(Message(text: 'Preparando consulta e analisando base de dados...', isUser: false, isSystem: true));
      });
      
      // Enhanced data fetching: Get everything relevant from Firebase
      DashboardStats? stats;
      List<Product> products = [];
      List<ContractEntity> contracts = [];
      List<OrderEntity> orders = [];
      List<Quote> quotes = [];
      List<Client> clients = [];

      try {
        stats = ref.read(dashboardDataProvider).value;
        products = ref.read(productsStreamProvider).value ?? [];
        contracts = ref.read(contractsStreamProvider).value ?? [];
        orders = ref.read(ordersStreamProvider).value ?? [];
        quotes = ref.read(quotesStreamProvider).value ?? [];
        clients = ref.read(clientsStreamProvider).value ?? [];

        // Force wait if any critical list is empty
        final futures = <Future>[];
        if (stats == null) futures.add(ref.read(dashboardDataProvider.future));
        if (products.isEmpty) futures.add(ref.read(productsStreamProvider.future));
        if (quotes.isEmpty) futures.add(ref.read(quotesStreamProvider.future));
        
        if (futures.isNotEmpty) {
          await Future.wait(futures).timeout(const Duration(seconds: 15));
          // Refresh values after waiting
          stats ??= ref.read(dashboardDataProvider).value;
          if (products.isEmpty) products = ref.read(productsStreamProvider).value ?? [];
          if (quotes.isEmpty) quotes = ref.read(quotesStreamProvider).value ?? [];
          if (contracts.isEmpty) contracts = ref.read(contractsStreamProvider).value ?? [];
          if (orders.isEmpty) orders = ref.read(ordersStreamProvider).value ?? [];
          if (clients.isEmpty) clients = ref.read(clientsStreamProvider).value ?? [];
        }
      } catch (e) {
        print('AI Context Warning: Data fetch partial or timed out ($e)');
      }

      // Explicit mapping for AI (Include status for zero stock clarity)
      final inventorySummary = products.map((p) => {
        'sku': p.code,
        'item': p.description,
        'marca': p.brand,
        'preco': p.totalPrice,
        'qtd': p.quantity,
        'status': p.quantity > 0 ? 'EM_ESTOQUE' : 'ESGOTADO_REPOSICAO_NECESSARIA',
      }).toList();

      if (inventorySummary.isEmpty && products.isNotEmpty) {
        print('INTERNAL ERROR: Inventory summary is empty but products list has ${products.length} items');
      }

      final quotesSummary = quotes.take(20).map((q) => {
        'orc': q.code,
        'clie': q.clientName,
        'total': q.totalAmount,
        'data': q.createdAt.toIso8601String().split('T')[0],
      }).toList();

      final clientsSummary = clients.take(20).map((c) => {
        'nome': c.name,
        'cidade': c.address.city,
      }).toList();

      final contractsSummary = contracts.take(10).map((c) => {
        'cl': c.clientName,
        'val': c.value,
        'st': c.status,
      }).toList();

      final ordersSummary = orders.take(10).map((o) => {
        'id': o.id.substring(0, 5),
        'cl': o.clientName,
        'v': o.totalValue,
      }).toList();
      
      final contextData = {
        'TABELA_DE_ESTOQUE_PRODUTOS': inventorySummary,
        'LISTA_ORCAMENTOS': quotesSummary,
        'LISTA_CLIENTES': clientsSummary,
        'RELATORIO_FINANCEIRO': stats?.totalOrdersValue ?? 0,
      };

      if (mounted) {
        setState(() {
          _isLoading = true;
        });
      }

      // Final step: Call AI with generous timeout for cold starts
      final response = await ref.read(aiServiceProvider)
          .askAssistant(text, contextData: contextData)
          .timeout(const Duration(seconds: 50));
      
      if (mounted) {
        setState(() {
          _messages.add(Message(text: response, isUser: false));
          _isLoading = false;
        });
        _scrollToBottom();
      }

    } catch (e) {
      if (mounted) {
         setState(() {
          _messages.add(Message(text: 'Erro ao conectar com a IA: $e', isUser: false));
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _uploadPdf() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true, // Important for Web to get bytes
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        
        // Show dialog to ask what to do with PDF if needed, or just default summary
        String? query = await showDialog<String>(
          context: context,
          builder: (context) {
             final controller = TextEditingController(text: 'Faça um resumo deste documento.');
             return AlertDialog(
               title: Text('Analisar ${file.name}'),
               content: TextField(
                 controller: controller,
                 decoration: const InputDecoration(labelText: 'O que você quer saber sobre o arquivo?'),
               ),
               actions: [
                 TextButton(onPressed: () => Navigator.pop(context, null), child: const Text('Cancelar')),
                 TextButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Analisar')),
               ],
             );
          }
        );

        if (query == null) return;

        setState(() {
          _messages.add(Message(text: 'Enviando PDF: ${file.name}...', isUser: false, isSystem: true));
          _isLoading = true;
        });
        
        final response = await ref.read(aiServiceProvider).uploadAndAnalyzePdf(
          file.bytes!, 
          file.name, 
          query: query,
        );

        if (mounted) {
          setState(() {
            _messages.add(Message(text: response, isUser: false));
            _isLoading = false;
          });
          _scrollToBottom();
        }
      }
    } catch (e) {
      setState(() {
        _messages.add(Message(text: 'Erro ao selecionar arquivo: $e', isUser: false));
        _isLoading = false;
      });
    }
  }

  void _scrollToBottom() {
     Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
    });
  }
}

class Message {
  final String text;
  final bool isUser;
  final bool isSystem;
  Message({required this.text, required this.isUser, this.isSystem = false});
}
