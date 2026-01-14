
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/supplier.dart';

abstract class SupplierRepository {
  Future<void> createSupplier(Supplier supplier);
  Future<void> updateSupplier(Supplier supplier);
  Stream<List<Supplier>> getSuppliers();
  Future<void> deleteSupplier(String id);
}

class SupplierRepositoryImpl implements SupplierRepository {
  final FirebaseFirestore _firestore;

  SupplierRepositoryImpl(this._firestore);

  @override
  Future<void> createSupplier(Supplier supplier) async {
    final supplierToSave = supplier.createdAt == null 
        ? supplier.copyWith(createdAt: DateTime.now()) 
        : supplier;

    final json = supplierToSave.toJson();
    // Force nested object conversion
    json['address'] = supplierToSave.address.toJson();

    await _firestore
        .collection('suppliers')
        .doc(supplier.id)
        .set(json);
  }

  @override
  Future<void> updateSupplier(Supplier supplier) async {
    final json = supplier.toJson();
    // Force nested object conversion
    json['address'] = supplier.address.toJson();

    await _firestore
        .collection('suppliers')
        .doc(supplier.id)
        .update(json);
  }

  @override
  Stream<List<Supplier>> getSuppliers() {
    return _firestore.collection('suppliers').orderBy('name').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Supplier.fromJson(doc.data()))
          .toList();
    });
  }

  @override
  Future<void> deleteSupplier(String id) async {
    await _firestore.collection('suppliers').doc(id).delete();
  }
}
