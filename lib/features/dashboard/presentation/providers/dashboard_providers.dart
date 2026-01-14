
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sistema_iyh/features/quotes/domain/entities/quote.dart';
import 'package:sistema_iyh/features/orders/domain/entities/order_entity.dart';
import 'package:sistema_iyh/features/clients/domain/entities/client.dart';
import 'package:sistema_iyh/features/quotes/presentation/providers/quote_providers.dart';
import 'package:sistema_iyh/features/orders/presentation/providers/order_providers.dart';
import 'package:sistema_iyh/features/clients/presentation/providers/client_providers.dart';

part 'dashboard_providers.g.dart';

class DashboardStats {
  final double totalQuotesValue;
  final int activeOrdersCount;
  final int newClientsCount;
  final int pendingQuotesCount;
  final double totalOrdersValue;
  final List<OrderEntity> recentOrders;
  final Map<int, double> weeklySales; // Key: WeekDay (1-7), Value: Total

  DashboardStats({
    required this.totalQuotesValue,
    required this.activeOrdersCount,
    required this.newClientsCount,
    required this.pendingQuotesCount,
    required this.totalOrdersValue,
    required this.recentOrders,
    required this.weeklySales,
  });
}

@riverpod
Future<DashboardStats> dashboardData(Ref ref) async {
  // Mantém este provedor vivo para evitar o erro "disposed during loading"
  ref.keepAlive();
  
  final quotes = await ref.watch(quotesStreamProvider.future);
  final orders = await ref.watch(ordersStreamProvider.future);
  final clients = await ref.watch(clientsStreamProvider.future);

  // 1. Total Quotes Value (Sum of all quotes)
  final totalQuotesValue = quotes.fold<double>(0.0, (sum, q) => sum + q.totalAmount);

  // 2. Pending Quotes
  final pendingQuotesCount = quotes.where((q) => q.status == 'PENDING').length;

  // 3. Active Orders (Not Delivered or Canceled)
  final activeOrdersCount = orders.where((o) => o.status != 'DELIVERED' && o.status != 'CANCELED').length;
  final totalOrdersValue = orders.fold<double>(0.0, (sum, o) => sum + o.totalValue);

  // 4. New Clients (Total for now)
  final newClientsCount = clients.length; 

  // 5. Recent Orders (Top 5 sorted by date desc)
  final recentOrders = List<OrderEntity>.from(orders)
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final top5Orders = recentOrders.take(5).toList();

  // 6. Weekly Sales (Last 7 days sales for Chart)
  final now = DateTime.now();
  final Map<int, double> weeklySales = {for (var i = 1; i <= 7; i++) i: 0.0};
  
  for (var order in orders) {
    if (order.createdAt.isAfter(now.subtract(const Duration(days: 7)))) {
       weeklySales[order.createdAt.weekday] = (weeklySales[order.createdAt.weekday] ?? 0.0) + order.totalValue;
    }
  }

  return DashboardStats(
    totalQuotesValue: totalQuotesValue,
    activeOrdersCount: activeOrdersCount,
    newClientsCount: newClientsCount,
    pendingQuotesCount: pendingQuotesCount,
    totalOrdersValue: totalOrdersValue,
    recentOrders: top5Orders,
    weeklySales: weeklySales,
  );
}
