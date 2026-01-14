
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/contract_entity.dart';

abstract class ContractRepository {
  Future<void> createContract(ContractEntity contract);
  Future<void> updateContract(ContractEntity contract);
  Future<void> deleteContract(String id);
  Stream<List<ContractEntity>> getContracts();
}

class ContractRepositoryImpl implements ContractRepository {
  final FirebaseFirestore _firestore;

  ContractRepositoryImpl(this._firestore);

  @override
  Future<void> createContract(ContractEntity contract) async {
    await _firestore
        .collection('contracts')
        .doc(contract.id)
        .set(contract.toJson());
  }

  @override
  Future<void> updateContract(ContractEntity contract) async {
    await _firestore
        .collection('contracts')
        .doc(contract.id)
        .update(contract.toJson());
  }

  @override
  Future<void> deleteContract(String id) async {
    await _firestore.collection('contracts').doc(id).delete();
  }

  @override
  Stream<List<ContractEntity>> getContracts() {
    return _firestore
        .collection('contracts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return ContractEntity.fromJson(data);
      }).toList();
    });
  }
}
