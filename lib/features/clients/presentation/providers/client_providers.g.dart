// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(clientRepository)
final clientRepositoryProvider = ClientRepositoryProvider._();

final class ClientRepositoryProvider extends $FunctionalProvider<
    ClientRepository,
    ClientRepository,
    ClientRepository> with $Provider<ClientRepository> {
  ClientRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'clientRepositoryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$clientRepositoryHash();

  @$internal
  @override
  $ProviderElement<ClientRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ClientRepository create(Ref ref) {
    return clientRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ClientRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ClientRepository>(value),
    );
  }
}

String _$clientRepositoryHash() => r'67e0d36ba4b4432119ee364c3cab6a4ee61b853d';

@ProviderFor(clientsStream)
final clientsStreamProvider = ClientsStreamProvider._();

final class ClientsStreamProvider extends $FunctionalProvider<
        AsyncValue<List<Client>>, List<Client>, Stream<List<Client>>>
    with $FutureModifier<List<Client>>, $StreamProvider<List<Client>> {
  ClientsStreamProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'clientsStreamProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$clientsStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<Client>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Client>> create(Ref ref) {
    return clientsStream(ref);
  }
}

String _$clientsStreamHash() => r'cf26c930c58ddb9cd618aad40498623e43717b52';

@ProviderFor(ClientController)
final clientControllerProvider = ClientControllerProvider._();

final class ClientControllerProvider
    extends $AsyncNotifierProvider<ClientController, void> {
  ClientControllerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'clientControllerProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$clientControllerHash();

  @$internal
  @override
  ClientController create() => ClientController();
}

String _$clientControllerHash() => r'058a22aa2ecd171b1201d8ca3a336efdbbc6d7c9';

abstract class _$ClientController extends $AsyncNotifier<void> {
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
