
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/client_providers.dart';
import 'add_client_page.dart';
import 'client_detail_page.dart';

class ClientListPage extends ConsumerStatefulWidget {
  const ClientListPage({super.key});

  @override
  ConsumerState<ClientListPage> createState() => _ClientListPageState();
}

class _ClientListPageState extends ConsumerState<ClientListPage> {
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
                        'Gestão de Clientes',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold, // Removed AppColors.textDark
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Gerencie seus parceiros e contatos',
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
                      MaterialPageRoute(builder: (_) => const AddClientPage()),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Novo Cliente'),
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
                hintText: 'Buscar por nome, CNPJ ou código...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).cardColor,
              ),
              onChanged: (value) {
                setState(() {}); // Simple mock search trigger
              },
            ),
            const SizedBox(height: 24),

            // Client List Table
            Expanded(
              child: Consumer(
                builder: (context, ref, child) {
                  final clientsAsync = ref.watch(clientsStreamProvider);

                  return clientsAsync.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text('Erro ao carregar: $err')),
                    data: (clients) {
                      if (clients.isEmpty) {
                        return const Center(child: Text('Nenhum cliente cadastrado.'));
                      }

                      // Simple local filter
                      final filteredClients = calculateFilteredClients(clients);

                      if (filteredClients.isEmpty) {
                         return const Center(child: Text('Nenhum cliente encontrado na busca.'));
                      }

                      return Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SingleChildScrollView(
                              child: DataTable(
                                headingRowColor: WidgetStateProperty.all(
                                  Theme.of(context).scaffoldBackgroundColor,
                                ),
                                dataRowMinHeight: 60,
                                dataRowMaxHeight: 60,
                                columnSpacing: 32,
                                columns: const [
                                  DataColumn(label: Text('Cliente')),
                                  DataColumn(label: Text('Contato')),
                                  DataColumn(label: Text('Cidade/UF')),
                                  DataColumn(label: Text('CNPJ')),
                                  DataColumn(label: Text('Ações')),
                                ],
                                rows: filteredClients.map((client) {
                                  return DataRow(
                                    cells: [
                                      DataCell(
                                        InkWell(
                                          onTap: () {
                                            Navigator.push(
                                              context, 
                                              MaterialPageRoute(builder: (_) => ClientDetailPage(client: client))
                                            );
                                          },
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 40,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                  color: Colors.indigo.withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: const Icon(Icons.business, color: Colors.indigo),
                                              ),
                                              const SizedBox(width: 12),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    client.name,
                                                    style: const TextStyle(fontWeight: FontWeight.w600, decoration: TextDecoration.underline),
                                                  ),
                                                  Text(
                                                    client.code,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Theme.of(context).textTheme.bodySmall?.color,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      DataCell(Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(client.contactPerson),
                                          Text(client.email, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                        ],
                                      )),
                                      DataCell(Text('${client.address.city}/${client.address.state}')),
                                      DataCell(Text(client.cnpj)),
                                      DataCell(
                                        Row(
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit_outlined, size: 20),
                                              onPressed: () {
                                                Navigator.push(
                                                  context, 
                                                  MaterialPageRoute(builder: (_) => AddClientPage(clientToEdit: client))
                                                );
                                              },
                                              tooltip: 'Editar',
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                                              onPressed: () {
                                                 ref.read(clientControllerProvider.notifier).deleteClient(client.id);
                                              },
                                              tooltip: 'Excluir',
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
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
  
  List<dynamic> calculateFilteredClients(List<dynamic> clients) {
       final query = _searchController.text.toLowerCase();
       if (query.isEmpty) return clients;
       return clients.where((c) {
          return c.name.toLowerCase().contains(query) || 
                 c.code.toLowerCase().contains(query) ||
                 c.cnpj.contains(query);
       }).toList();
  }
}
