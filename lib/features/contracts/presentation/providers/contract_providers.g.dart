// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contract_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(contractRepository)
final contractRepositoryProvider = ContractRepositoryProvider._();

final class ContractRepositoryProvider extends $FunctionalProvider<
    ContractRepository,
    ContractRepository,
    ContractRepository> with $Provider<ContractRepository> {
  ContractRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'contractRepositoryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$contractRepositoryHash();

  @$internal
  @override
  $ProviderElement<ContractRepository> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ContractRepository create(Ref ref) {
    return contractRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ContractRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ContractRepository>(value),
    );
  }
}

String _$contractRepositoryHash() =>
    r'd504fd1b413ec94f5b60380d9713dbdb56eb4ed5';

@ProviderFor(contractsStream)
final contractsStreamProvider = ContractsStreamProvider._();

final class ContractsStreamProvider extends $FunctionalProvider<
        AsyncValue<List<ContractEntity>>,
        List<ContractEntity>,
        Stream<List<ContractEntity>>>
    with
        $FutureModifier<List<ContractEntity>>,
        $StreamProvider<List<ContractEntity>> {
  ContractsStreamProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'contractsStreamProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$contractsStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<ContractEntity>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<ContractEntity>> create(Ref ref) {
    return contractsStream(ref);
  }
}

String _$contractsStreamHash() => r'cd149dff18c4562ebf1cafa49f70236b3697e86a';

@ProviderFor(ContractController)
final contractControllerProvider = ContractControllerProvider._();

final class ContractControllerProvider
    extends $AsyncNotifierProvider<ContractController, void> {
  ContractControllerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'contractControllerProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$contractControllerHash();

  @$internal
  @override
  ContractController create() => ContractController();
}

String _$contractControllerHash() =>
    r'590fcd06b0885ca4f755db4d143803b16b717f03';

abstract class _$ContractController extends $AsyncNotifier<void> {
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
