
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/supplier.dart';
import '../../data/repositories/supplier_repository_impl.dart';

part 'supplier_providers.g.dart';

@riverpod
SupplierRepository supplierRepository(Ref ref) {
  return SupplierRepositoryImpl(FirebaseFirestore.instance);
}

@riverpod
Stream<List<Supplier>> suppliersStream(Ref ref) {
  final repository = ref.watch(supplierRepositoryProvider);
  return repository.getSuppliers();
}

@riverpod
class SupplierController extends _$SupplierController {
  @override
  FutureOr<void> build() {}

  Future<void> addSupplier(Supplier supplier) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref.read(supplierRepositoryProvider).createSupplier(supplier));
    if (ref.mounted) state = result;
  }

  Future<void> updateSupplier(Supplier supplier) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref.read(supplierRepositoryProvider).updateSupplier(supplier));
    if (ref.mounted) state = result;
  }
  
  Future<void> deleteSupplier(String id) async {
     state = const AsyncLoading();
     final result = await AsyncValue.guard(() => ref.read(supplierRepositoryProvider).deleteSupplier(id));
     if (ref.mounted) state = result;
  }
}
