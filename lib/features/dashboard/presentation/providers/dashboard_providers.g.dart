// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dashboardData)
final dashboardDataProvider = DashboardDataProvider._();

final class DashboardDataProvider extends $FunctionalProvider<
        AsyncValue<DashboardStats>, DashboardStats, FutureOr<DashboardStats>>
    with $FutureModifier<DashboardStats>, $FutureProvider<DashboardStats> {
  DashboardDataProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'dashboardDataProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$dashboardDataHash();

  @$internal
  @override
  $FutureProviderElement<DashboardStats> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DashboardStats> create(Ref ref) {
    return dashboardData(ref);
  }
}

String _$dashboardDataHash() => r'951e8cd86039d312399e5bb63bfd24f61cd734f4';
