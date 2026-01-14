
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/quote.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/pdf_service.dart';
import 'package:printing/printing.dart';

class QuoteDetailPage extends ConsumerWidget {
  final Quote quote;

  const QuoteDetailPage({super.key, required this.quote});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final dateFormat = DateFormat('dd/MM/yyyy');

    Future<void> showPrintOptions() async {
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
                subtitle: const Text('Com valores e totais'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await Printing.layoutPdf(
                    onLayout: (format) => PdfService().generateQuotePdf(quote, isCommercial: false),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('Espelho (Comercial)'),
                subtitle: const Text('Apenas quantidades e entregas (Sem valores)'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await Printing.layoutPdf(
                    onLayout: (format) => PdfService().generateQuotePdf(quote, isCommercial: true),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Orçamento ${quote.code}'),
        actions: [
          IconButton(
            onPressed: showPrintOptions,
            icon: const Icon(Icons.print),
            tooltip: 'Imprimir',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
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
                        Text(
                          'Status: ${_getStatusLabel(quote.status)}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _getStatusColor(quote.status),
                          ),
                        ),
                        Text(
                          dateFormat.format(quote.createdAt),
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        child: const Icon(Icons.person, color: AppColors.primary),
                      ),
                      title: Text(quote.clientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: const Text('Cliente'),
                    ),
                    if (quote.planName != null) ...[
                      const Divider(height: 24),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: Colors.purple.withOpacity(0.1),
                          child: const Icon(Icons.card_membership, color: Colors.purple),
                        ),
                        title: Text(quote.planName!, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text('Plano Associado'),
                      ),
                    ]
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Items List
            Text(
              'Itens do Orçamento',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: quote.items.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final item = quote.items[index];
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
                    currencyFormat.format(quote.totalAmount),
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
      case 'PENDING': return 'Pendente';
      case 'APPROVED': return 'Faturado';
      case 'DECLINED': return 'Recusado';
      case 'CONVERTED': return 'Faturado';
      case 'DELETED': return 'Excluído';
      default: return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PENDING': return Colors.orange;
      case 'APPROVED': return Colors.green;
      case 'CONVERTED': return Colors.green;
      case 'DECLINED': return Colors.red;
      case 'DELETED': return Colors.grey;
      default: return Colors.grey;
    }
  }
}
