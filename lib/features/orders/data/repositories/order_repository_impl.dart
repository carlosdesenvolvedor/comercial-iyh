
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/order_entity.dart';

abstract class OrderRepository {
  Future<void> createOrder(OrderEntity order);
  Future<void> updateOrder(OrderEntity order);
  Future<void> deleteOrder(String id);
  Stream<List<OrderEntity>> getOrders();
}

class OrderRepositoryImpl implements OrderRepository {
  final FirebaseFirestore _firestore;

  OrderRepositoryImpl(this._firestore);

  @override
  Future<void> createOrder(OrderEntity order) async {
    await _firestore.collection('orders').doc(order.id).set(order.toJson());
  }

  @override
  Future<void> updateOrder(OrderEntity order) async {
    await _firestore.collection('orders').doc(order.id).update(order.toJson());
  }

  @override
  Future<void> deleteOrder(String id) async {
    await _firestore.collection('orders').doc(id).delete();
  }

  @override
  Stream<List<OrderEntity>> getOrders() {
    return _firestore.collection('orders').orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => OrderEntity.fromJson(doc.data())).toList();
    });
  }
}
