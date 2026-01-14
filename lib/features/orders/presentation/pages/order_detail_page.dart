
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/pdf_service.dart';
import '../../domain/entities/order_entity.dart';
import '../providers/order_providers.dart';

class OrderDetailPage extends ConsumerStatefulWidget {
  final OrderEntity order;

  const OrderDetailPage({super.key, required this.order});

  @override
  ConsumerState<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends ConsumerState<OrderDetailPage> {
  late DateTime? _restockDate;
  late DateTime? _periodClosingDate;
  late DateTime? _budgetDate;

  @override
  void initState() {
    super.initState();
    _restockDate = widget.order.restockDate;
    _periodClosingDate = widget.order.periodClosingDate;
    _budgetDate = widget.order.budgetDate;
  }

  Future<void> _selectDate(BuildContext context, String type) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (type == 'budget') _budgetDate = picked;
        if (type == 'restock') _restockDate = picked;
        if (type == 'closing') _periodClosingDate = picked;
      });
      
      final updatedOrder = widget.order.copyWith(
        budgetDate: _budgetDate,
        restockDate: _restockDate,
        periodClosingDate: _periodClosingDate,
      );
      
      await ref.read(orderControllerProvider.notifier).updateOrder(updatedOrder);
    }
  }

  Future<void> _showPrintOptions() async {
      await showModalBottomSheet(
        context: context,
        builder: (ctx) => Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Selecione o Tipo de Impressão', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.insert_chart_outlined),
                title: const Text('Completo (Analítico)'),
                subtitle: const Text('Com valores, totais e datas técnicas'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await Printing.layoutPdf(
                    onLayout: (format) => PdfService().generateOrderPdf(widget.order, isCommercial: false),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('Espelho (Comercial)'),
                subtitle: const Text('Apenas quantidades (Sem valores ou datas técnicas)'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await Printing.layoutPdf(
                    onLayout: (format) => PdfService().generateOrderPdf(widget.order, isCommercial: true),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      );
    }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text('Pedido ${widget.order.id.substring(0, 8).toUpperCase()}'),
        actions: [
          IconButton(
            onPressed: _showPrintOptions,
            icon: const Icon(Icons.print),
            tooltip: 'Imprimir Pedido',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status and Main Dates
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Status: ${_getStatusLabel(widget.order.status)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _getStatusColor(widget.order.status),
                              ),
                            ),
                            if (widget.order.quoteId != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Ref. Orçamento: #${widget.order.quoteId}',
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ]
                          ],
                        ),
                        Text(
                          'Emissão: ${dateFormat.format(widget.order.createdAt)}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                    const Divider(height: 32),
                    
                    // Technical Dates Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _DateButton(
                          label: 'Orçamento',
                          date: _budgetDate,
                          onTap: () => _selectDate(context, 'budget'),
                        ),
                        _DateButton(
                          label: 'Reposição',
                          date: _restockDate,
                          onTap: () => _selectDate(context, 'restock'),
                        ),
                        _DateButton(
                          label: 'Fechamento',
                          date: _periodClosingDate,
                          onTap: () => _selectDate(context, 'closing'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),

            // Client Info
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: const Icon(Icons.person, color: AppColors.primary),
              ),
              title: Text(widget.order.clientName, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Cliente'),
            ),
            
            const SizedBox(height: 24),

            // Items List
            Text(
              'Itens do Pedido',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.order.items.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final item = widget.order.items[index];
                return ListTile(
                  title: Text(item.productName),
                  subtitle: Text('${item.quantity} x ${currencyFormat.format(item.unitPrice)}'),
                  trailing: Text(
                    currencyFormat.format(item.total),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
            
            const Divider(height: 32),

            // Totals
            Align(
              alignment: Alignment.centerRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Total', style: Theme.of(context).textTheme.titleMedium),
                  Text(
                    currencyFormat.format(widget.order.totalValue),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'ANALYSIS': return 'Em Análise';
      case 'SHOPPING': return 'Em Compras';
      case 'FINISHED': return 'Finalizado';
      case 'DELIVERY_ROUTE': return 'Em Rota';
      case 'DELIVERED_1': return '1ª Entrega';
      case 'SHIPPED': return 'Enviado';
      case 'DELIVERED': return 'Entregue';
      case 'CANCELED': return 'Cancelado';
      default: return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'ANALYSIS': return Colors.orange;
      case 'SHOPPING': return Colors.blue;
      case 'FINISHED': return Colors.teal;
      case 'DELIVERY_ROUTE': return Colors.purple;
      case 'DELIVERED_1': return Colors.green;
      case 'CANCELED': return Colors.red;
      default: return Colors.grey;
    }
  }
}

class _DateButton extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;

  const _DateButton({required this.label, this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        TextButton(
          onPressed: onTap,
          child: Text(
            date != null ? DateFormat('dd/MM/yyyy').format(date!) : 'Definir',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
