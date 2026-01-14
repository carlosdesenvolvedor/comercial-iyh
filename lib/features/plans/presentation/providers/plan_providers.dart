
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/plan_entity.dart';
import '../../domain/repositories/plan_repository.dart';
import '../../data/repositories/plan_repository_impl.dart';

part 'plan_providers.g.dart';

@riverpod
PlanRepository planRepository(Ref ref) {
  return PlanRepositoryImpl(FirebaseFirestore.instance);
}

@riverpod
Stream<List<PlanEntity>> plansStream(Ref ref) {
  final repository = ref.watch(planRepositoryProvider);
  return repository.getPlans();
}

@riverpod
class PlanController extends _$PlanController {
  @override
  FutureOr<void> build() {}

  Future<void> createPlan(PlanEntity plan) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref.read(planRepositoryProvider).createPlan(plan));
    if (ref.mounted) state = result;
  }

  Future<void> updatePlan(PlanEntity plan) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref.read(planRepositoryProvider).updatePlan(plan));
    if (ref.mounted) state = result;
  }

  Future<void> deletePlan(String id) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref.read(planRepositoryProvider).deletePlan(id));
    if (ref.mounted) state = result;
  }
}
