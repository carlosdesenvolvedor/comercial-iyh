
import '../entities/plan_entity.dart';

abstract class PlanRepository {
  Future<void> createPlan(PlanEntity plan);
  Future<void> updatePlan(PlanEntity plan);
  Future<void> deletePlan(String id);
  Stream<List<PlanEntity>> getPlans();
}
