
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/plan_entity.dart';
import '../../domain/repositories/plan_repository.dart';

class PlanRepositoryImpl implements PlanRepository {
  final FirebaseFirestore _firestore;

  PlanRepositoryImpl(this._firestore);

  @override
  Future<void> createPlan(PlanEntity plan) async {
    await _firestore.collection('plans').doc(plan.id).set(plan.toJson());
  }

  @override
  Future<void> updatePlan(PlanEntity plan) async {
    await _firestore.collection('plans').doc(plan.id).update(plan.toJson());
  }

  @override
  Future<void> deletePlan(String id) async {
    await _firestore.collection('plans').doc(id).delete();
  }

  @override
  Stream<List<PlanEntity>> getPlans() {
    return _firestore.collection('plans').orderBy('name').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => PlanEntity.fromJson(doc.data() as Map<String, dynamic>)).toList();
    });
  }
}
