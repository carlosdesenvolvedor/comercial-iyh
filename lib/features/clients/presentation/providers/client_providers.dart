
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/client.dart';
import '../../data/repositories/client_repository_impl.dart';

part 'client_providers.g.dart';

@riverpod
ClientRepository clientRepository(Ref ref) {
  return ClientRepositoryImpl(FirebaseFirestore.instance);
}

@riverpod
Stream<List<Client>> clientsStream(Ref ref) {
  ref.keepAlive();
  final repository = ref.watch(clientRepositoryProvider);
  return repository.getClients();
}

@riverpod
class ClientController extends _$ClientController {
  @override
  FutureOr<void> build() {}

  Future<void> addClient(Client client) async {
    state = const AsyncLoading();
    final repo = ref.read(clientRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.createClient(client));
    if (ref.mounted) state = result;
  }

  Future<void> updateClient(Client client) async {
    state = const AsyncLoading();
    final repo = ref.read(clientRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.updateClient(client));
    if (ref.mounted) state = result;
  }
  
  Future<void> deleteClient(String id) async {
     state = const AsyncLoading();
     final repo = ref.read(clientRepositoryProvider);
     final result = await AsyncValue.guard(() => repo.deleteClient(id));
     if (ref.mounted) state = result;
  }
}
