// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_branding_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(catalogBrandingRepository)
final catalogBrandingRepositoryProvider = CatalogBrandingRepositoryProvider._();

final class CatalogBrandingRepositoryProvider extends $FunctionalProvider<
    CatalogBrandingRepository,
    CatalogBrandingRepository,
    CatalogBrandingRepository> with $Provider<CatalogBrandingRepository> {
  CatalogBrandingRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'catalogBrandingRepositoryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$catalogBrandingRepositoryHash();

  @$internal
  @override
  $ProviderElement<CatalogBrandingRepository> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CatalogBrandingRepository create(Ref ref) {
    return catalogBrandingRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CatalogBrandingRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CatalogBrandingRepository>(value),
    );
  }
}

String _$catalogBrandingRepositoryHash() =>
    r'5f2f17d4a437ef372901f6b93ae45b2fa622e723';

@ProviderFor(catalogBrandingStream)
final catalogBrandingStreamProvider = CatalogBrandingStreamProvider._();

final class CatalogBrandingStreamProvider extends $FunctionalProvider<
        AsyncValue<CatalogBranding>, CatalogBranding, Stream<CatalogBranding>>
    with $FutureModifier<CatalogBranding>, $StreamProvider<CatalogBranding> {
  CatalogBrandingStreamProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'catalogBrandingStreamProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$catalogBrandingStreamHash();

  @$internal
  @override
  $StreamProviderElement<CatalogBranding> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<CatalogBranding> create(Ref ref) {
    return catalogBrandingStream(ref);
  }
}

String _$catalogBrandingStreamHash() =>
    r'7197e3244becc5e188a41a79de1c27efea2ef55f';

@ProviderFor(CatalogBrandingController)
final catalogBrandingControllerProvider = CatalogBrandingControllerProvider._();

final class CatalogBrandingControllerProvider
    extends $AsyncNotifierProvider<CatalogBrandingController, void> {
  CatalogBrandingControllerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'catalogBrandingControllerProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$catalogBrandingControllerHash();

  @$internal
  @override
  CatalogBrandingController create() => CatalogBrandingController();
}

String _$catalogBrandingControllerHash() =>
    r'86714d98bfdf380ee38485affd47b0a84ea2e46b';

abstract class _$CatalogBrandingController extends $AsyncNotifier<void> {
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
