// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quote_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(quoteRepository)
final quoteRepositoryProvider = QuoteRepositoryProvider._();

final class QuoteRepositoryProvider extends $FunctionalProvider<QuoteRepository,
    QuoteRepository, QuoteRepository> with $Provider<QuoteRepository> {
  QuoteRepositoryProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'quoteRepositoryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$quoteRepositoryHash();

  @$internal
  @override
  $ProviderElement<QuoteRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  QuoteRepository create(Ref ref) {
    return quoteRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QuoteRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QuoteRepository>(value),
    );
  }
}

String _$quoteRepositoryHash() => r'25a7861ed2fe18c77db5972d73ab63c0baaeaaca';

@ProviderFor(quotesStream)
final quotesStreamProvider = QuotesStreamProvider._();

final class QuotesStreamProvider extends $FunctionalProvider<
        AsyncValue<List<Quote>>, List<Quote>, Stream<List<Quote>>>
    with $FutureModifier<List<Quote>>, $StreamProvider<List<Quote>> {
  QuotesStreamProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'quotesStreamProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$quotesStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<Quote>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Quote>> create(Ref ref) {
    return quotesStream(ref);
  }
}

String _$quotesStreamHash() => r'48d6bfc1c9e4dbe8c9a447bd04821f8697e2bd13';

@ProviderFor(QuoteController)
final quoteControllerProvider = QuoteControllerProvider._();

final class QuoteControllerProvider
    extends $AsyncNotifierProvider<QuoteController, void> {
  QuoteControllerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'quoteControllerProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$quoteControllerHash();

  @$internal
  @override
  QuoteController create() => QuoteController();
}

String _$quoteControllerHash() => r'45a24a7334e2c5fa035b784e2431d410dc04d2ac';

abstract class _$QuoteController extends $AsyncNotifier<void> {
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
