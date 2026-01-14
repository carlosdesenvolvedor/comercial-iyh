
import '../entities/catalog_branding.dart';

abstract class CatalogBrandingRepository {
  Future<void> saveBranding(CatalogBranding branding);
  Stream<CatalogBranding> getBranding();
}
