
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

import '../../domain/entities/service_package.dart';
import '../../data/repositories/package_repository_impl.dart';

// Repository Provider
final packageRepositoryProvider = Provider<PackageRepository>((ref) {
  return PackageRepositoryImpl(FirebaseFirestore.instance);
});

// Stream Provider
final packagesStreamProvider = StreamProvider<List<ServicePackage>>((ref) {
  final repository = ref.watch(packageRepositoryProvider);
  return repository.getPackages();
});

// Controller Provider
final packageControllerProvider = AsyncNotifierProvider<PackageController, void>(() {
  return PackageController();
});

class PackageController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> createPackage(ServicePackage package) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(packageRepositoryProvider).createPackage(package));
  }

  Future<void> updatePackage(ServicePackage package) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(packageRepositoryProvider).updatePackage(package));
  }
  
  Future<void> deletePackage(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(packageRepositoryProvider).deletePackage(id));
  }
}
