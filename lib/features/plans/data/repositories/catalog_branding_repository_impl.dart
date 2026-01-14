
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/catalog_branding.dart';
import '../../domain/repositories/catalog_branding_repository.dart';

class CatalogBrandingRepositoryImpl implements CatalogBrandingRepository {
  final FirebaseFirestore _firestore;

  CatalogBrandingRepositoryImpl(this._firestore);

  @override
  Future<void> saveBranding(CatalogBranding branding) async {
    await _firestore.collection('config').doc('catalog_branding').set(branding.toJson());
  }

  @override
  Stream<CatalogBranding> getBranding() {
    return _firestore.collection('config').doc('catalog_branding').snapshots().map((doc) {
      if (doc.exists) {
        return CatalogBranding.fromJson(doc.data() as Map<String, dynamic>);
      }
      return const CatalogBranding();
    });
  }
}
