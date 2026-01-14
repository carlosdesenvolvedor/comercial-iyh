
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/supplier_providers.dart';
import 'add_supplier_page.dart';

class SupplierListPage extends ConsumerStatefulWidget {
  const SupplierListPage({super.key});

  @override
  ConsumerState<SupplierListPage> createState() => _SupplierListPageState();
}

class _SupplierListPageState extends ConsumerState<SupplierListPage> {
  final _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gestão de Fornecedores',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Gerencie sua cadeia de suprimentos',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddSupplierPage()),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Novo Fornecedor'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Search Bar
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar fornecedor...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).cardColor,
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
            const SizedBox(height: 24),

            // List
            Expanded(
              child: Consumer(
                builder: (context, ref, child) {
                  final suppliersAsync = ref.watch(suppliersStreamProvider);

                  return suppliersAsync.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text('Erro ao carregar: $err')),
                    data: (suppliers) {
                      if (suppliers.isEmpty) {
                        return const Center(child: Text('Nenhum fornecedor cadastrado.'));
                      }

                      final filtered = suppliers.where((s) => 
                          s.name.toLowerCase().contains(_searchController.text.toLowerCase()) || 
                          s.code.toLowerCase().contains(_searchController.text.toLowerCase())
                      ).toList();

                      if (filtered.isEmpty) {
                         return const Center(child: Text('Nenhum fornecedor encontrado.'));
                      }

                      return ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final supplier = filtered[index];
                          return Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.grey.withOpacity(0.1))
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.teal.withOpacity(0.1),
                                child: const Icon(Icons.local_shipping, color: Colors.teal),
                              ),
                              title: Text(supplier.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${supplier.contactPerson} • Min: R\$ ${supplier.minOrderValue}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () {
                                       Navigator.push(
                                        context, 
                                        MaterialPageRoute(builder: (_) => AddSupplierPage(supplierToEdit: supplier))
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                    onPressed: () {
                                      ref.read(supplierControllerProvider.notifier).deleteSupplier(supplier.id);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                      );
                    },
                  );
                }
              ),
            ),
          ],
        ),
      ),
    );
  }
}
