
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/client.dart';

abstract class ClientRepository {
  Future<void> createClient(Client client);
  Future<void> updateClient(Client client);
  Stream<List<Client>> getClients();
  Future<void> deleteClient(String id);
}

class ClientRepositoryImpl implements ClientRepository {
  final FirebaseFirestore _firestore;

  ClientRepositoryImpl(this._firestore);

  @override
  Future<void> createClient(Client client) async {
    // Ensure createdAt is set if null
    final clientToSave = client.id.isEmpty 
        ? client.copyWith(createdAt: DateTime.now()) 
        : client.createdAt == null ? client.copyWith(createdAt: DateTime.now()) : client;

    final json = clientToSave.toJson();
    // Force nested object conversion if needed (workaround for explicitToJson issue)
    json['address'] = clientToSave.address.toJson();

    await _firestore
        .collection('clients')
        .doc(clientToSave.id)
        .set(json);
  }

  @override
  Future<void> updateClient(Client client) async {
    final json = client.toJson();
    // Force nested object conversion
    json['address'] = client.address.toJson();

    await _firestore
        .collection('clients')
        .doc(client.id)
        .update(json);
  }

  @override
  Stream<List<Client>> getClients() {
    return _firestore.collection('clients').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Client.fromJson(doc.data()))
          .toList();
    });
  }

  @override
  Future<void> deleteClient(String id) async {
    await _firestore.collection('clients').doc(id).delete();
  }
}
