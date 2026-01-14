
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/quote.dart';
import '../providers/quote_providers.dart';
import '../../../orders/domain/entities/order_entity.dart';
import '../../../orders/presentation/providers/order_providers.dart';
import 'add_quote_page.dart';
import 'quote_detail_page.dart';

class QuoteListPage extends ConsumerStatefulWidget {
  const QuoteListPage({super.key});

  @override
  ConsumerState<QuoteListPage> createState() => _QuoteListPageState();
}

class _QuoteListPageState extends ConsumerState<QuoteListPage> {
  int _selectedFilterIndex = 0; // 0: Pendentes, 1: Faturados (Approved/Converted)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Orçamentos',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gerencie suas propostas comerciais',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Filters
            Row(
              children: [
                _buildFilterChip(0, 'Pendentes', Icons.pending_actions),
                const SizedBox(width: 12),
                _buildFilterChip(1, 'Faturados', Icons.check_circle_outline),
              ],
            ),
            const SizedBox(height: 24),

            // Quote List
            Expanded(
              child: Consumer(
                builder: (context, ref, child) {
                  final quotesAsync = ref.watch(quotesStreamProvider);

                  return quotesAsync.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text('Erro ao carregar: $err')),
                    data: (quotes) {
                      // Apply Filter
                      final filteredQuotes = quotes.where((q) {
                        if (_selectedFilterIndex == 0) {
                          return q.status == 'PENDING';
                        } else {
                          return q.status == 'APPROVED' || q.status == 'CONVERTED';
                        }
                      }).toList();

                      if (filteredQuotes.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _selectedFilterIndex == 0 ? Icons.pending_outlined : Icons.assignment_turned_in_outlined,
                                size: 64, color: Colors.grey.withOpacity(0.5)
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _selectedFilterIndex == 0 
                                  ? 'Nenhum orçamento pendente.' 
                                  : 'Nenhum orçamento faturado.',
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ],
                          )
                        );
                      }

                      return ListView.separated(
                        itemCount: filteredQuotes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final quote = filteredQuotes[index];
                          return Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: Colors.grey.withOpacity(0.2)),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(quote.status).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.request_quote,
                                  color: _getStatusColor(quote.status),
                                ),
                              ),
                              title: Text(
                                '${quote.code} - ${quote.clientName}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text('${quote.items.length} itens • Total: R\$ ${quote.totalAmount.toStringAsFixed(2)}'),
                                  Text(
                                    'Data: ${_formatDate(quote.createdAt)}',
                                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (quote.status == 'PENDING') 
                                    IconButton(
                                      icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                                      onPressed: () => _approveAndConvert(ref, quote),
                                      tooltip: 'Faturar (Criar Pedido)',
                                    ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                    onPressed: () {
                                       ref.read(quoteControllerProvider.notifier).deleteQuote(quote.id);
                                    },
                                    tooltip: 'Excluir',
                                  ),
                                ],
                              ),
                              onTap: () {
                                Navigator.push(
                                  context, 
                                  MaterialPageRoute(builder: (_) => QuoteDetailPage(quote: quote))
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddQuotePage()),
          );
        },
        label: const Text('Novo Orçamento'),
        icon: const Icon(Icons.add),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildFilterChip(int index, String label, IconData icon) {
    final isSelected = _selectedFilterIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedFilterIndex = index),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon, 
              size: 18, 
              color: isSelected ? Colors.white : Colors.grey[600]
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[800],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PENDING': return Colors.orange;
      case 'APPROVED': return Colors.green;
      case 'CONVERTED': return Colors.green;
      case 'DECLINED': return Colors.red;
      default: return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2,'0')}/${date.month.toString().padLeft(2,'0')}/${date.year}';
  }

  Future<void> _approveAndConvert(WidgetRef ref, Quote quote) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Faturar Orçamento?'),
        content: Text('Deseja aprovar o orçamento ${quote.code} e gerar um pedido de venda?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Faturar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
       // 1. Create Order
       final orderItems = quote.items.map((item) => OrderItem(
         productId: item.productId,
         productName: item.productName,
         quantity: item.quantity.toDouble(),
         unitPrice: item.unitPrice,
         total: item.total,
       )).toList();

       final order = OrderEntity(
         id: const Uuid().v4(),
         quoteId: quote.id,
         clientId: quote.clientId,
         clientName: quote.clientName,
         items: orderItems,
         totalValue: quote.totalAmount, // This might need to be overridden by Plan Value if a Plan exists
         status: 'ANALYSIS', // Initial Status
         createdAt: DateTime.now(),
         budgetDate: quote.createdAt, // Inheriting Budget Date
         // costValue: Calculate cost sum from items if we had cost in QuoteItem, for now we will assume it's implicit or 0
       );

       await ref.read(orderControllerProvider.notifier).createOrder(order);

       // 2. Update Quote Status to APPROVED
       final updatedQuote = quote.copyWith(status: 'APPROVED');
       
       await ref.read(quoteControllerProvider.notifier).updateQuote(updatedQuote);
       
       if (context.mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Orçamento Faturado! Pedido #${order.id.substring(0,6)} criado.')),
         );
       }
    }
  }
}
