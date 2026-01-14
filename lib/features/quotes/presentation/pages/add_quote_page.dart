
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../domain/entities/quote.dart';
import '../providers/quote_providers.dart';
import '../../../clients/presentation/providers/client_providers.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../../plans/presentation/providers/plan_providers.dart';
import '../../../clients/domain/entities/client.dart';
import '../../../products/domain/entities/product.dart';
import '../../../plans/domain/entities/plan_entity.dart';

class AddQuotePage extends ConsumerStatefulWidget {
  const AddQuotePage({super.key});

  @override
  ConsumerState<AddQuotePage> createState() => _AddQuotePageState();
}

class _AddQuotePageState extends ConsumerState<AddQuotePage> {
  Client? _selectedClient;
  PlanEntity? _selectedPlan;
  final List<QuoteItem> _items = [];
  
  Product? _selectedProduct;
  final _quantityController = TextEditingController(text: '1');

  // Dates moved to Orders

  double get _totalAmount => _items.fold(0, (sum, item) => sum + item.total);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Novo Orçamento'),
      ),
      body: Row(
        children: [
          // Left Panel: Form & Items
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Client Selection
                  Text('Cliente', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Consumer(
                    builder: (context, ref, _) {
                      final clientsAsync = ref.watch(clientsStreamProvider);
                      return clientsAsync.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (_,__) => const Text('Erro ao carregar clientes'),
                        data: (clients) {
                          return DropdownButtonFormField<Client>(
                            value: _selectedClient,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              hintText: 'Selecione um cliente',
                            ),
                            items: clients.map((c) => DropdownMenuItem(
                              value: c, 
                              child: Text(c.name)
                            )).toList(),
                            onChanged: (val) => setState(() => _selectedClient = val),
                          );
                        }
                      );
                    }
                  ),
                  
                  const SizedBox(height: 16),

                  // Plan Selection
                  Text('Pacote / Plano', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Consumer(
                    builder: (context, ref, _) {
                      final plansAsync = ref.watch(plansStreamProvider);
                      return plansAsync.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (_,__) => const Text('Erro ao carregar planos'),
                        data: (plans) {
                          return DropdownButtonFormField<PlanEntity>(
                            value: _selectedPlan,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              hintText: 'Selecione um plano (Opcional)',
                            ),
                            items: plans.map((p) => DropdownMenuItem(
                              value: p, 
                              child: Text('${p.name} - R\$ ${p.value.toStringAsFixed(2)}')
                            )).toList(),
                            onChanged: (val) => setState(() => _selectedPlan = val),
                          );
                        }
                      );
                    }
                  ),

                  const SizedBox(height: 16),

                  
                  const SizedBox(height: 16),
                  
                  // Add Item Section
                  Text('Adicionar Item', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: InkWell(
                            onTap: () => _showProductSearchDialog(context),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Produto',
                                border: OutlineInputBorder(),
                                suffixIcon: Icon(Icons.search),
                              ),
                              child: Text(
                                _selectedProduct?.description ?? 'Clique para buscar produto',
                                style: TextStyle(
                                  color: _selectedProduct == null ? Colors.grey : null,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 1,
                          child: TextField(
                            controller: _quantityController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Qtd',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        IconButton.filled(
                          onPressed: _addItem,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  
                  // Items List
                  Expanded(
                    child: ListView.separated(
                      itemCount: _items.length,
                      separatorBuilder: (_,__) => const Divider(),
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return ListTile(
                          title: Text(item.productName),
                          subtitle: Text('${item.quantity}x R\$ ${item.unitPrice}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'R\$ ${item.total.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                onPressed: () => setState(() => _items.removeAt(index)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Right Panel: Summary
          Expanded(
            flex: 1,
            child: Container(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Resumo', style: Theme.of(context).textTheme.headlineSmall),
                  const Divider(),
                  const SizedBox(height: 16),
                  _buildSummaryRow('Subtotal Itens', _totalAmount),
                  _buildSummaryRow('Desconto', 0.0),
                  const Divider(),
                  _buildSummaryRow('Total Geral', _totalAmount, isTotal: true),
                  
                  const Spacer(),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: Consumer(
                      builder: (context, ref, _) {
                         final state = ref.watch(quoteControllerProvider);
                         return ElevatedButton(
                          onPressed: state.isLoading ? null : _saveQuote,
                          child: state.isLoading 
                              ? const CircularProgressIndicator(color: Colors.white) 
                              : const Text('Salvar Orçamento'),
                        );
                      }
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  void _addItem() {
    if (_selectedProduct == null) return;
    final qty = int.tryParse(_quantityController.text) ?? 1;
    if (qty <= 0) return;

    final newItem = QuoteItem(
      productId: _selectedProduct!.id,
      productName: _selectedProduct!.description, 
      quantity: qty,
      unitPrice: _selectedProduct!.totalPrice,
      total: _selectedProduct!.totalPrice * qty,
    );

    setState(() {
      _items.add(newItem);
    });
  }

  Future<void> _saveQuote() async {
    if (_selectedClient == null || _items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione um cliente e adicione itens.')),
      );
      return;
    }

    final newQuote = Quote(
      id: const Uuid().v4(),
      code: 'ORC${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      clientId: _selectedClient!.id,
      clientName: _selectedClient!.name,
      items: _items,
      totalAmount: _totalAmount,
      packageId: _selectedPlan?.id,
      planId: _selectedPlan?.id,
      planName: _selectedPlan?.name,
      status: 'PENDING',
      createdAt: DateTime.now(),
    );

    await ref.read(quoteControllerProvider.notifier).createQuote(newQuote);

    if (context.mounted) {
       Navigator.pop(context);
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Orçamento criado com sucesso!')),
      );
    }
  }

  void _showProductSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Buscar Produto'),
              content: SizedBox(
                width: 500,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Digite o nome ou código...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 300,
                      child: Consumer(
                        builder: (context, ref, _) {
                          final productsAsync = ref.watch(productsStreamProvider);
                          return productsAsync.when(
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (e,__) => Text('Erro: $e'),
                            data: (products) {
                              final filtered = products.where((p) => 
                                p.description.toLowerCase().contains(searchQuery) || 
                                p.code.toLowerCase().contains(searchQuery)
                              ).toList();

                              return ListView.builder(
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final p = filtered[index];
                                  return ListTile(
                                    title: Text(p.description),
                                    subtitle: Text('SKU: ${p.code} - Marca: ${p.brand}'),
                                    trailing: Text('R\$ ${p.totalPrice.toStringAsFixed(2)}', 
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                                    onTap: () {
                                      this.setState(() => _selectedProduct = p);
                                      Navigator.pop(context);
                                    },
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
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar')),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSummaryRow(String label, double value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            fontSize: isTotal ? 18 : 14,
          )),
          Text(
            'R\$ ${value.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 18 : 14,
              color: isTotal ? AppColors.primary : null,
            ),
          ),
        ],
      ),
    );
  }
}
