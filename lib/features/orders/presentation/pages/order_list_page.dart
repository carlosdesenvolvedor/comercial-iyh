
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/order_entity.dart';
import '../providers/order_providers.dart';
import '../../presentation/pages/order_detail_page.dart';

class OrderListPage extends ConsumerWidget {
  const OrderListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check if we have orders
    final ordersAsync = ref.watch(ordersStreamProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ordersAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  const Text(
                    'Nenhum pedido encontrado.',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(24),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final order = orders[index];
              return _buildOrderCard(context, order, ref);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Erro ao carregar pedidos: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
             const SnackBar(content: Text('Para criar um pedido, converta um Orçamento aprovado.')),
          );
        },
        label: const Text('Novo Pedido'),
        icon: const Icon(Icons.add),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderEntity order, WidgetRef ref) {
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withOpacity(0.2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderDetailPage(order: order),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.inventory_2_outlined, color: AppColors.primary),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.clientName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Pedido #${order.id.substring(0, 6).toUpperCase()}',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildStatusBadge(order.status),
                ],
              ),
              const Divider(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Data', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(dateFormat.format(order.createdAt), style: const TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Itens', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text('${order.items.length} itens', style: const TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Total', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(
                        currencyFormat.format(order.totalValue),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                     if (order.status == 'ANALYSIS') ...[
                        TextButton.icon(
                          onPressed: () => _updateStatus(ref, order, 'SHOPPING'),
                          icon: const Icon(Icons.shopping_bag_outlined, size: 16),
                          label: const Text('Comprar'),
                          style: TextButton.styleFrom(foregroundColor: Colors.blue),
                        ),
                     ],
                     if (order.status == 'SHOPPING') ...[
                        TextButton.icon(
                          onPressed: () => _updateStatus(ref, order, 'FINISHED'),
                          icon: const Icon(Icons.check_circle_outline, size: 16),
                          label: const Text('Finalizar Prod.'),
                          style: TextButton.styleFrom(foregroundColor: Colors.teal),
                        ),
                     ],
                     if (order.status == 'FINISHED') ...[
                        TextButton.icon(
                          onPressed: () => _updateStatus(ref, order, 'DELIVERY_ROUTE'),
                          icon: const Icon(Icons.local_shipping_outlined, size: 16),
                          label: const Text('Rota'),
                          style: TextButton.styleFrom(foregroundColor: Colors.orange),
                        ),
                     ],
                     if (order.status == 'DELIVERY_ROUTE') ...[
                        TextButton.icon(
                          onPressed: () => _updateStatus(ref, order, 'DELIVERED_1'),
                          icon: const Icon(Icons.task_alt, size: 16),
                          label: const Text('Entregar'),
                          style: TextButton.styleFrom(foregroundColor: Colors.green),
                        ),
                     ],
                   const SizedBox(width: 8),
                   IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _confirmDelete(context, ref, order.id),
                   ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;
    IconData icon;

    switch (status) {
      case 'PENDING': // Legacy
      case 'ANALYSIS':
        color = Colors.orange;
        label = 'Análise';
        icon = Icons.analytics_outlined;
        break;
      case 'SHOPPING':
        color = Colors.blue;
        label = 'Compras';
        icon = Icons.shopping_cart_outlined;
        break;
      case 'FINISHED':
        color = Colors.teal;
        label = 'Finalizado';
        icon = Icons.check_circle_outline;
        break;
      case 'DELIVERY_ROUTE':
        color = Colors.purple;
        label = 'Em Rota';
        icon = Icons.local_shipping_outlined;
        break;
      case 'DELIVERED_1':
      case 'DELIVERED': // Legacy
        color = Colors.green;
        label = '1ª Entrega';
        icon = Icons.done_all;
        break;
      case 'CANCELED':
        color = Colors.red;
        label = 'Cancelado';
        icon = Icons.cancel;
        break;
      default:
        color = Colors.grey;
        label = status;
        icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateStatus(WidgetRef ref, OrderEntity order, String newStatus) async {
      final updatedOrder = order.copyWith(status: newStatus);
      await ref.read(orderControllerProvider.notifier).updateOrder(updatedOrder);
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Pedido?'),
        content: const Text('Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(orderControllerProvider.notifier).deleteOrder(id);
    }
  }
}
