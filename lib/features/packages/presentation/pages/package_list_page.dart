
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/service_package.dart';
import '../providers/package_providers.dart';
import 'add_package_page.dart';

class PackageListPage extends ConsumerWidget {
  const PackageListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packagesAsync = ref.watch(packagesStreamProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: packagesAsync.when(
        data: (packages) {
          if (packages.isEmpty) {
            return const Center(child: Text('Nenhum pacote encontrado.'));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, 
              childAspectRatio: 0.8,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: packages.length,
            itemBuilder: (context, index) {
              final package = packages[index];
              return _buildPackageCard(package);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Erro: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AddPackagePage()));
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildPackageCard(ServicePackage package) {
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.primary),
                const SizedBox(height: 16),
                Text(
                  package.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  package.description,
                  style: const TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            Column(
              children: [
                Text(
                  currencyFormat.format(package.price),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                if (package.isRecurring)
                   Text('/ ${package.frequency}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    child: const Text('Editar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
