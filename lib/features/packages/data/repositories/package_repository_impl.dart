
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/service_package.dart';

abstract class PackageRepository {
  Future<void> createPackage(ServicePackage package);
  Future<void> updatePackage(ServicePackage package);
  Future<void> deletePackage(String id);
  Stream<List<ServicePackage>> getPackages();
}

class PackageRepositoryImpl implements PackageRepository {
  final FirebaseFirestore _firestore;

  PackageRepositoryImpl(this._firestore);

  @override
  Future<void> createPackage(ServicePackage package) async {
    await _firestore.collection('packages').doc(package.id).set(package.toJson());
  }

  @override
  Future<void> updatePackage(ServicePackage package) async {
    await _firestore.collection('packages').doc(package.id).update(package.toJson());
  }

  @override
  Future<void> deletePackage(String id) async {
    await _firestore.collection('packages').doc(id).delete();
  }

  @override
  Stream<List<ServicePackage>> getPackages() {
    return _firestore.collection('packages').orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => ServicePackage.fromJson(doc.data())).toList();
    });
  }
}
