
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/contract_entity.dart';
import '../../data/repositories/contract_repository_impl.dart';

part 'contract_providers.g.dart';

@riverpod
ContractRepository contractRepository(Ref ref) {
  return ContractRepositoryImpl(FirebaseFirestore.instance);
}

@riverpod
Stream<List<ContractEntity>> contractsStream(Ref ref) {
  ref.keepAlive();
  final repository = ref.watch(contractRepositoryProvider);
  return repository.getContracts();
}

@riverpod
class ContractController extends _$ContractController {
  @override
  FutureOr<void> build() {}

  Future<void> createContract(ContractEntity contract) async {
    state = const AsyncLoading();
    final repo = ref.read(contractRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.createContract(contract));
    if (ref.mounted) state = result;
  }

  Future<void> updateContract(ContractEntity contract) async {
    state = const AsyncLoading();
    final repo = ref.read(contractRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.updateContract(contract));
    if (ref.mounted) state = result;
  }

  Future<void> deleteContract(String id) async {
    state = const AsyncLoading();
    final repo = ref.read(contractRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.deleteContract(id));
    if (ref.mounted) state = result;
  }
}
