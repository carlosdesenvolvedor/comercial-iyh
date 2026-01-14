
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/client.dart';
import '../../../../features/quotes/presentation/providers/quote_providers.dart';
import '../../../../features/orders/presentation/providers/order_providers.dart';
import '../../../../features/quotes/presentation/pages/quote_detail_page.dart';
import '../../../../features/orders/presentation/pages/order_detail_page.dart';

class ClientDetailPage extends ConsumerWidget {
  final Client client;

  const ClientDetailPage({super.key, required this.client});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(client.name),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Orçamentos'),
              Tab(text: 'Pedidos'),
            ],
          ),
        ),
        body: Column(
          children: [
             _buildClientHeader(context),
             Expanded(
               child: TabBarView(
                 children: [
                   _buildQuotesTab(context, ref),
                   _buildOrdersTab(context, ref),
                 ],
               ),
             ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: Theme.of(context).cardColor,
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: Text(client.name.substring(0, 1).toUpperCase(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(client.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(client.email, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildInfoColumn('Código', client.code),
              _buildInfoColumn('CNPJ', client.cnpj),
              _buildInfoColumn('Contato', client.contactPerson),
              _buildInfoColumn('Cidade', '${client.address.city}/${client.address.state}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildQuotesTab(BuildContext context, WidgetRef ref) {
    final quotesAsync = ref.watch(quotesStreamProvider);
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return quotesAsync.when(
      data: (quotes) {
        final clientQuotes = quotes.where((q) => q.clientId == client.id).toList();

        if (clientQuotes.isEmpty) {
          return const Center(child: Text('Nenhum orçamento encontrado para este cliente.'));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: clientQuotes.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final quote = clientQuotes[index];
            return Card(
              child: ListTile(
                title: Text('Orçamento #${quote.code}'),
                subtitle: Text(DateFormat('dd/MM/yyyy').format(quote.createdAt)),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(currencyFormat.format(quote.totalAmount), style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(quote.status, style: TextStyle(color: quote.status == 'PENDING' ? Colors.orange : Colors.green, fontSize: 12)),
                  ],
                ),
                onTap: () {
                   Navigator.push(context, MaterialPageRoute(builder: (_) => QuoteDetailPage(quote: quote)));
                },
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Erro: $e')),
    );
  }

  Widget _buildOrdersTab(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersStreamProvider);
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return ordersAsync.when(
      data: (orders) {
        final clientOrders = orders.where((o) => o.clientId == client.id).toList();

        if (clientOrders.isEmpty) {
          return const Center(child: Text('Nenhum pedido encontrado para este cliente.'));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: clientOrders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final order = clientOrders[index];
            return Card(
              child: ListTile(
                title: Text('Pedido #${order.id.substring(0,6).toUpperCase()}'),
                subtitle: Text(DateFormat('dd/MM/yyyy').format(order.createdAt)),
                 trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(currencyFormat.format(order.totalValue), style: const TextStyle(fontWeight: FontWeight.bold)),
                    _buildStatusBadge(order.status),
                  ],
                ),
                onTap: () {
                   Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailPage(order: order)));
                },
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Erro: $e')),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;

    switch (status) {
      case 'PENDING':
        color = Colors.orange;
        label = 'Pendente';
        break;
      case 'PROCESSING':
        color = Colors.blue;
        label = 'Produção';
        break;
      case 'SHIPPED':
        color = Colors.purple;
        label = 'Enviado';
        break;
      case 'DELIVERED':
        color = Colors.green;
        label = 'Entregue';
        break;
      default:
        color = Colors.grey;
        label = status;
    }
    return Text(label, style: TextStyle(color: color, fontSize: 12));
  }
}
