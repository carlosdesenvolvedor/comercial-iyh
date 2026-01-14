
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

import '../../domain/entities/order_entity.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../../products/domain/entities/product.dart';

// Repository Provider
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepositoryImpl(FirebaseFirestore.instance);
});

// Stream Provider
final ordersStreamProvider = StreamProvider<List<OrderEntity>>((ref) {
  ref.keepAlive();
  final repository = ref.watch(orderRepositoryProvider);
  return repository.getOrders();
});

// Controller Provider
final orderControllerProvider = AsyncNotifierProvider<OrderController, void>(() {
  return OrderController();
});

class OrderController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> createOrder(OrderEntity order) async {
    state = const AsyncLoading();
    final productRepo = ref.read(productRepositoryProvider);
    final orderRepo = ref.read(orderRepositoryProvider);
    
    final result = await AsyncValue.guard(() async {
      // Deduct stock for each item
      for (final item in order.items) {
        final product = await productRepo.getProduct(item.productId);
        if (product != null) {
          final newQuantity = product.quantity - item.quantity;
          final updatedProduct = product.copyWith(quantity: newQuantity);
          await productRepo.updateProduct(updatedProduct);
        }
      }
      
      // Create Order
      await orderRepo.createOrder(order);
    });
    if (ref.mounted) state = result;
  }

  Future<void> updateOrder(OrderEntity order) async {
    state = const AsyncLoading();
    final repo = ref.read(orderRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.updateOrder(order));
    if (ref.mounted) state = result;
  }
  
  Future<void> deleteOrder(String id) async {
    state = const AsyncLoading();
    final repo = ref.read(orderRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.deleteOrder(id));
    if (ref.mounted) state = result;
  }
}
