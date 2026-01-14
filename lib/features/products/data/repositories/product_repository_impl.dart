
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/product.dart';

abstract class ProductRepository {
  Future<void> createProduct(Product product);
  Future<void> updateProduct(Product product);
  Stream<List<Product>> getProducts();
  Future<Product?> getProduct(String id);
  Future<void> deleteProduct(String id);
  Future<void> bulkUpdate(List<Product> products);
  Future<void> deleteAllProducts();
}

class ProductRepositoryImpl implements ProductRepository {
  final FirebaseFirestore _firestore;

  ProductRepositoryImpl(this._firestore);

  @override
  Future<void> createProduct(Product product) async {
    await _firestore
        .collection('products')
        .doc(product.id)
        .set(product.toJson());
  }

  @override
  Stream<List<Product>> getProducts() {
    return _firestore.collection('products').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Product.fromJson(doc.data()))
          .toList();
    });
  }

  @override
  Future<void> updateProduct(Product product) async {
    await _firestore
        .collection('products')
        .doc(product.id)
        .update(product.toJson());
  }

  @override
  Future<void> deleteProduct(String id) async {
    await _firestore.collection('products').doc(id).delete();
  }

  @override
  Future<Product?> getProduct(String id) async {
    final doc = await _firestore.collection('products').doc(id).get();
    if (doc.exists && doc.data() != null) {
      return Product.fromJson(doc.data()!);
    }
    return null;
  }

  @override
  Future<void> bulkUpdate(List<Product> products) async {
    final batch = _firestore.batch();
    for (var product in products) {
      final docRef = _firestore.collection('products').doc(product.id);
      batch.set(docRef, product.toJson(), SetOptions(merge: true));
    }
    await batch.commit();
  }

  @override
  Future<void> deleteAllProducts() async {
    final collection = _firestore.collection('products');
    final snapshots = await collection.get();
    
    // Process in batches of 500 (Firestore limit)
    for (var i = 0; i < snapshots.docs.length; i += 500) {
      final batch = _firestore.batch();
      final end = (i + 500 < snapshots.docs.length) ? i + 500 : snapshots.docs.length;
      for (var j = i; j < end; j++) {
        batch.delete(snapshots.docs[j].reference);
      }
      await batch.commit();
    }
  }
}
