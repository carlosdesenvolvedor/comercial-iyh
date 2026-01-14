
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/catalog_branding.dart';
import '../../domain/repositories/catalog_branding_repository.dart';
import '../../data/repositories/catalog_branding_repository_impl.dart';

part 'catalog_branding_providers.g.dart';

@Riverpod(keepAlive: true)
CatalogBrandingRepository catalogBrandingRepository(Ref ref) {
  return CatalogBrandingRepositoryImpl(FirebaseFirestore.instance);
}

@Riverpod(keepAlive: true)
Stream<CatalogBranding> catalogBrandingStream(Ref ref) {
  final repository = ref.watch(catalogBrandingRepositoryProvider);
  return repository.getBranding();
}

@riverpod
class CatalogBrandingController extends _$CatalogBrandingController {
  @override
  FutureOr<void> build() {}

  Future<void> updateBranding(CatalogBranding branding) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      await ref.read(catalogBrandingRepositoryProvider).saveBranding(branding);
    });
    if (ref.mounted) state = result;
  }
}
