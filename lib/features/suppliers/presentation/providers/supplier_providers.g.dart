// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supplier_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(supplierRepository)
final supplierRepositoryProvider = SupplierRepositoryProvider._();

final class SupplierRepositoryProvider extends $FunctionalProvider<
    SupplierRepository,
    SupplierRepository,
    SupplierRepository> with $Provider<SupplierRepository> {
  SupplierRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'supplierRepositoryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$supplierRepositoryHash();

  @$internal
  @override
  $ProviderElement<SupplierRepository> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SupplierRepository create(Ref ref) {
    return supplierRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SupplierRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SupplierRepository>(value),
    );
  }
}

String _$supplierRepositoryHash() =>
    r'51556b897bec7422f1ba1cf751bc7ead6aeb2ecf';

@ProviderFor(suppliersStream)
final suppliersStreamProvider = SuppliersStreamProvider._();

final class SuppliersStreamProvider extends $FunctionalProvider<
        AsyncValue<List<Supplier>>, List<Supplier>, Stream<List<Supplier>>>
    with $FutureModifier<List<Supplier>>, $StreamProvider<List<Supplier>> {
  SuppliersStreamProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'suppliersStreamProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$suppliersStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<Supplier>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Supplier>> create(Ref ref) {
    return suppliersStream(ref);
  }
}

String _$suppliersStreamHash() => r'ac9b6827f8a6d6950b6818d529283bc36dc7ff9a';

@ProviderFor(SupplierController)
final supplierControllerProvider = SupplierControllerProvider._();

final class SupplierControllerProvider
    extends $AsyncNotifierProvider<SupplierController, void> {
  SupplierControllerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'supplierControllerProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$supplierControllerHash();

  @$internal
  @override
  SupplierController create() => SupplierController();
}

String _$supplierControllerHash() =>
    r'5759258a05386b4b0ca396927ae4e523187549f8';

abstract class _$SupplierController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<void>, void>,
        AsyncValue<void>,
        Object?,
        Object?>;
    element.handleCreate(ref, build);
  }
}
