
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/product.dart';
import '../../data/repositories/product_repository_impl.dart';

part 'product_providers.g.dart';

@riverpod
ProductRepository productRepository(Ref ref) {
  return ProductRepositoryImpl(FirebaseFirestore.instance);
}

@riverpod
Stream<List<Product>> productsStream(Ref ref) {
  ref.keepAlive();
  final repository = ref.watch(productRepositoryProvider);
  return repository.getProducts();
}

@riverpod
class ProductController extends _$ProductController {
  @override
  FutureOr<void> build() {}

  Future<void> addProduct(Product product) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref.read(productRepositoryProvider).createProduct(product));
    if (ref.mounted) state = result;
  }

  Future<void> updateProduct(Product product) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref.read(productRepositoryProvider).updateProduct(product));
    if (ref.mounted) state = result;
  }
  
  Future<void> deleteProduct(String id) async {
     state = const AsyncLoading();
     final repository = ref.read(productRepositoryProvider);
     final result = await AsyncValue.guard(() => repository.deleteProduct(id));
     if (ref.mounted) state = result;
  }

  Future<void> bulkUpdate(List<Product> products) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref.read(productRepositoryProvider).bulkUpdate(products));
    if (ref.mounted) state = result;
  }

  Future<void> deleteAllProducts() async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref.read(productRepositoryProvider).deleteAllProducts());
    if (ref.mounted) state = result;
  }
}
