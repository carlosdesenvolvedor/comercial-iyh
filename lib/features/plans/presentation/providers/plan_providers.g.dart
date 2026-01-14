// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(planRepository)
final planRepositoryProvider = PlanRepositoryProvider._();

final class PlanRepositoryProvider
    extends $FunctionalProvider<PlanRepository, PlanRepository, PlanRepository>
    with $Provider<PlanRepository> {
  PlanRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'planRepositoryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$planRepositoryHash();

  @$internal
  @override
  $ProviderElement<PlanRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PlanRepository create(Ref ref) {
    return planRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlanRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlanRepository>(value),
    );
  }
}

String _$planRepositoryHash() => r'69a3cfdd546fde1fef8184b3b47f2bb5ac170a43';

@ProviderFor(plansStream)
final plansStreamProvider = PlansStreamProvider._();

final class PlansStreamProvider extends $FunctionalProvider<
        AsyncValue<List<PlanEntity>>,
        List<PlanEntity>,
        Stream<List<PlanEntity>>>
    with $FutureModifier<List<PlanEntity>>, $StreamProvider<List<PlanEntity>> {
  PlansStreamProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'plansStreamProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$plansStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<PlanEntity>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<PlanEntity>> create(Ref ref) {
    return plansStream(ref);
  }
}

String _$plansStreamHash() => r'c284dd6f84d28e19125c0635451671a840f21365';

@ProviderFor(PlanController)
final planControllerProvider = PlanControllerProvider._();

final class PlanControllerProvider
    extends $AsyncNotifierProvider<PlanController, void> {
  PlanControllerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'planControllerProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$planControllerHash();

  @$internal
  @override
  PlanController create() => PlanController();
}

String _$planControllerHash() => r'8f5de55ad7b8fcc897704abf38a7827df9e81947';

abstract class _$PlanController extends $AsyncNotifier<void> {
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
