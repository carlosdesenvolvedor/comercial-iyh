import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:csv/csv.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:sistema_iyh/core/utils/file_downloader.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sistema_iyh/core/theme/app_colors.dart';
import 'package:sistema_iyh/core/services/ai_service.dart';
import 'package:sistema_iyh/features/products/domain/entities/product.dart';
import 'package:sistema_iyh/features/products/presentation/pages/add_product_page.dart';
import 'package:sistema_iyh/core/services/image_upload_service.dart';
import 'package:sistema_iyh/features/products/presentation/providers/product_providers.dart';
import 'package:sistema_iyh/features/products/presentation/pages/hayamax_browser_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sistema_iyh/features/plans/domain/entities/catalog_branding.dart';
import 'package:sistema_iyh/core/utils/catalog_printer.dart';
import 'package:sistema_iyh/features/products/presentation/pages/market_browser_page.dart';

class ProductListPage extends ConsumerStatefulWidget {
  const ProductListPage({super.key});

  @override
  ConsumerState<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends ConsumerState<ProductListPage> {
  // Mock Data for Frontend development
  final List<Map<String, dynamic>> _mockProducts = [
    // ... existing mock data ...
  ];

  bool _isImporting = false;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showImportDialog(BuildContext context) async {
    final linkController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Importação Massiva & IA'),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Opção A: Cole o Link da Hayamax', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: linkController,
                      decoration: const InputDecoration(
                        hintText: 'https://loja.hayamax.com.br/...',
                        border: OutlineInputBorder(),
                        isDense: true,
                        contentPadding: EdgeInsets.all(12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _startScraping(linkController.text.trim());
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: const Icon(Icons.link),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                   Navigator.pop(ctx);
                   final result = await Navigator.push(
                     context,
                     MaterialPageRoute(builder: (context) => const HayamaxBrowserPage()),
                   );
                   if (result != null && result is String) {
                      _processVisualImport(result);
                   }
                },
                icon: const Icon(Icons.public, color: Colors.indigo),
                label: const Text('Abrir Navegador Hayamax (Login)'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
              
              const SizedBox(height: 24),
              const Row(children: [Expanded(child: Divider()), Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text("OU PDF")), Expanded(child: Divider())]),
              const SizedBox(height: 16),
              
              const Text('Opção B: Upload de Arquivo', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              
              _buildImportOption(
                icon: Icons.remove_red_eye,
                title: 'PDF Visual (Com Fotos)',
                subtitle: 'IA analisa visualmente e recorta fotos.',
                color: Colors.orange,
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAndUploadPdf(vision: true);
                },
              ),
              const SizedBox(height: 12),
              _buildImportOption(
                icon: Icons.description,
                title: 'PDF Texto (Rápido)',
                subtitle: 'Extração tradicional de tabelas.',
                color: Colors.blue,
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAndUploadPdf(vision: false);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        ],
      ),
    );
  }

  Widget _buildImportOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
          color: color.withOpacity(0.05),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color,
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Future<void> _startScraping(String url) async {
    if (url.isEmpty) return;
    
    setState(() => _isImporting = true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Iniciando raspagem técnica da Hayamax... Aguarde.')),
      );
    }

    try {
      final response = await ref.read(aiServiceProvider).scrapeHayamax(url);
      setState(() => _isImporting = false);
      
      if (mounted) {
        _processVisualImport(response);
      }
    } catch (e) {
      setState(() => _isImporting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro no Scraper: $e')));
      }
    }
  }

  Future<void> _pickAndUploadPdf({bool vision = false}) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );

      if (result != null) {
        final fileBytes = result.files.first.bytes;
        final fileName = result.files.first.name;

        if (fileBytes != null) {
          setState(() => _isImporting = true);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
               SnackBar(content: Text('Enviando PDF para análise ${vision ? 'visual' : 'de texto'}... Aguarde.')),
            );
          }

          final response = await ref.read(aiServiceProvider).uploadAndAnalyzePdf(fileBytes, fileName, vision: vision);
          
          setState(() => _isImporting = false);
          
          if (mounted) {
            if (vision) {
              _processVisualImport(response);
            } else {
              _processAiImport(response);
            }
          }
        }
      }
    } catch (e) {
      setState(() => _isImporting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao importar: $e')));
      }
    }
  }

  void _processVisualImport(String response) {
    try {
      final Map<String, dynamic> data = jsonDecode(response);
      final List<dynamic> productsList = data['products'] ?? [];

      showDialog(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('🚀 Revisão Visual (IA)'),
            content: SizedBox(
              width: 800,
              height: 500,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('A IA identificou os produtos abaixo com fotos. Revise antes de salvar.'),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: productsList.length,
                      itemBuilder: (context, index) {
                        final p = productsList[index];
                        return Card(
                          child: ListTile(
                            leading: p['imageBase64'] != null 
                              ? Builder(
                                  builder: (context) {
                                    try {
                                      String base64Str = p['imageBase64'].toString().trim();
                                      if (base64Str.contains(',')) {
                                        base64Str = base64Str.split(',').last;
                                      }
                                      // Remove any remaining whitespace or newlines that could break decoding
                                      base64Str = base64Str.replaceAll(RegExp(r'\s+'), '');
                                      
                                      return Image.memory(
                                        base64Decode(base64Str), 
                                        width: 50, 
                                        height: 50, 
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.grey),
                                      );
                                    } catch (e) {
                                      return const Icon(Icons.broken_image, color: Colors.grey);
                                    }
                                  },
                                )
                              : const Icon(Icons.image_not_supported),
                            title: Text(p['nome'] ?? 'Sem nome'),
                            subtitle: Text('Cód: ${p['codigo']} | Preço: R\$ ${p['preco']} | Un: ${p['unidade']}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () {
                                setDialogState(() => productsList.removeAt(index));
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  _saveVisualProducts(productsList);
                },
                child: const Text('Salvar Todos'),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      _processAiImport(response); // Fallback to raw view on error
    }
  }

  Future<void> _saveVisualProducts(List<dynamic> productList) async {
    setState(() => _isImporting = true);
    int savedCount = 0;
    
    try {
      final currentProducts = await ref.read(productsStreamProvider.future);
      final List<Product> toUpdate = [];

      for (var item in productList) {
        String? cloudUrl;
        if (item['imageBase64'] != null) {
          String base64Str = item['imageBase64'].toString().trim();
          if (base64Str.contains(',')) {
            base64Str = base64Str.split(',').last;
          }
          base64Str = base64Str.replaceAll(RegExp(r'\s+'), '');
          
          if (base64Str.isNotEmpty) {
            final bytes = base64Decode(base64Str);
            if (bytes.isNotEmpty) {
              cloudUrl = await ref.read(imageUploadServiceProvider).uploadImage(bytes);
            }
          }
        }

        final code = item['codigo']?.toString() ?? '';
        final existing = currentProducts.firstWhere((p) => p.code == code, orElse: () => Product(
          id: DateTime.now().millisecondsSinceEpoch.toString() + code,
          code: code,
          description: item['nome'] ?? '',
          costPrice: double.tryParse(item['preco'].toString()) ?? 0.0,
          margin: 30.0,
          totalPrice: (double.tryParse(item['preco'].toString()) ?? 0.0) * 1.3,
          category: 'Importação Visual',
          supplierId: 'hayamax',
          quantity: 0,
          model: '',
          marketAverage: 0,
          expectedProfit: 0,
          brand: '',
          imageUrl: cloudUrl,
        ));

        toUpdate.add(existing.copyWith(
          description: item['nome'] ?? existing.description,
          costPrice: double.tryParse(item['preco'].toString()) ?? existing.costPrice,
          totalPrice: (double.tryParse(item['preco'].toString()) ?? existing.costPrice) * (1 + (existing.margin / 100)),
          imageUrl: cloudUrl ?? existing.imageUrl,
        ));
      }

      if (toUpdate.isNotEmpty) {
        await ref.read(productControllerProvider.notifier).bulkUpdate(toUpdate);
        savedCount = toUpdate.length;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$savedCount produtos importados com sucesso!')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao salvar: $e')));
    } finally {
      setState(() => _isImporting = false);
    }
  }

  void _processAiImport(String response) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(children: [
          Icon(Icons.auto_awesome, color: Colors.purple),
          SizedBox(width: 8),
          Text('Importação Massiva')
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                'A IA analisou o PDF e extraiu os dados abaixo. Deseja aplicar as atualizações de estoque e preço no seu inventário técnico agora?'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4)),
              height: 200,
              width: double.infinity,
              child: SingleChildScrollView(
                  child: Text(response,
                      style: const TextStyle(
                          fontSize: 10, fontFamily: 'monospace'))),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              try {
                // Try to extract JSON from response
                String jsonStr = response;
                if (response.contains('```json')) {
                  jsonStr = response.split('```json')[1].split('```')[0].trim();
                } else if (response.contains('[')) {
                   int start = response.indexOf('[');
                   int end = response.lastIndexOf(']') + 1;
                   jsonStr = response.substring(start, end);
                }

                final List<dynamic> parsedData = jsonDecode(jsonStr);
                final List<Product> productsToUpdate = [];
                
                // Get current products to check for existing codes
                final currentProducts = await ref.read(productsStreamProvider.future);

                for (var item in parsedData) {
                  final code = item['code']?.toString() ?? '';
                  if (code.isEmpty) continue;

                  // Find if product already exists
                  final existingProduct = currentProducts.firstWhere(
                    (p) => p.code == code,
                    orElse: () => Product(
                      id: DateTime.now().millisecondsSinceEpoch.toString() + code,
                      code: code,
                      description: item['description'] ?? 'Sem descrição',
                      model: '',
                      brand: item['brand'] ?? '',
                      costPrice: double.tryParse(item['cost_price'].toString()) ?? 0.0,
                      margin: 30.0, // Default margin
                      totalPrice: (double.tryParse(item['cost_price'].toString()) ?? 0.0) * 1.3,
                      marketAverage: 0.0,
                      expectedProfit: 0.0,
                      category: 'Importado',
                      supplierId: 'hayamax',
                      quantity: double.tryParse(item['stock'].toString()) ?? 0.0,
                    ),
                  );

                  // Update existing or add new
                  final updatedProduct = existingProduct.copyWith(
                    description: item['description'] ?? existingProduct.description,
                    brand: item['brand'] ?? existingProduct.brand,
                    costPrice: double.tryParse(item['cost_price'].toString()) ?? existingProduct.costPrice,
                    totalPrice: (double.tryParse(item['cost_price'].toString()) ?? existingProduct.costPrice) * (1 + (existingProduct.margin / 100)),
                    quantity: double.tryParse(item['stock'].toString()) ?? existingProduct.quantity,
                  );

                  productsToUpdate.add(updatedProduct);
                }

                if (productsToUpdate.isNotEmpty) {
                  await ref.read(productControllerProvider.notifier).bulkUpdate(productsToUpdate);
                  
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${productsToUpdate.length} produtos atualizados/cadastrados com sucesso!'))
                    );
                  }
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erro ao processar dados da IA: $e'))
                  );
                }
              }
            },
            child: const Text('Confirmar Atualização'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportToCsv(List<Product> products) async {
    List<List<dynamic>> rows = [];
    
    // Header
    rows.add([
      "Código",
      "Descrição",
      "Marca",
      "Modelo",
      "Categoria",
      "Custo",
      "Preço Venda",
      "Margem (%)",
      "Estoque"
    ]);

    for (var p in products) {
      rows.add([
        p.code,
        p.description,
        p.brand,
        p.model,
        p.category,
        p.costPrice,
        p.totalPrice,
        p.margin,
        p.quantity,
      ]);
    }

    String csvContent = const ListToCsvConverter().convert(rows);
    
    await FileDownloader.downloadCsv(
      csvContent, 
      "iyh_inventario_${DateFormat('dd_MM_yyyy').format(DateTime.now())}.csv"
    );

    if (mounted) {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exportação concluída.')));
    }
  }

  Future<void> _showDeleteAllDialog(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Apagar Tudo?'),
        content: const Text('Isso removerá TODOS os produtos do banco de dados definitivamente. Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              await ref.read(productControllerProvider.notifier).deleteAllProducts();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Banco de dados limpo com sucesso!')),
                );
              }
            },
            child: const Text('APAGAR TUDO', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _generateInventoryCatalog() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    
    try {
      final products = await ref.read(productsStreamProvider.future);
      
      // Busca Branding do Firestore
      final doc = await FirebaseFirestore.instance.collection('config').doc('catalog_branding').get();
      CatalogBranding branding = doc.exists ? CatalogBranding.fromJson(doc.data()!) : const CatalogBranding();
      
      await CatalogPrinter.printInventoryCatalog(products, branding: branding);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao gerar catálogo: $e')));
      }
    } finally {
      if (mounted) Navigator.pop(context); // Fecha o loading
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isImporting) {
       return const Center(child: Column(
         mainAxisAlignment: MainAxisAlignment.center,
         children: [
           CircularProgressIndicator(),
           SizedBox(height: 16),
           Text('Processando PDF...'),
         ],
       ));
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 750;
        
        return Padding(
          padding: EdgeInsets.all(isMobile ? 16.0 : 24.0),
          child: Column(
            children: [
              // Action Bar
              if (isMobile)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Inventário',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddProductPage())),
                            icon: const Icon(Icons.add),
                            label: const Text('Novo'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildPopupMenuButton(context),
                      ],
                    ),
                  ],
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Inventário de Produtos',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddProductPage())),
                      icon: const Icon(Icons.add),
                      label: const Text('Novo Produto'),
                    ),
                    const SizedBox(width: 8),
                    _buildPopupMenuButton(context),
                  ],
                  ),
              const SizedBox(height: 16),
          
          // Filters Area (Mock)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 600) {
                  return Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                        decoration: InputDecoration(
                          hintText: 'Buscar por nome, código ou marca...',
                          prefixIcon: const Icon(Icons.search),
                          fillColor: Theme.of(context).scaffoldBackgroundColor,
                          border: OutlineInputBorder(
                             borderRadius: BorderRadius.circular(8),
                             borderSide: BorderSide.none
                          )
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(label: 'Categoria', icon: Icons.keyboard_arrow_down),
                            const SizedBox(width: 8),
                            _FilterChip(label: 'Estoque', icon: Icons.filter_list),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () {}, 
                              icon: const Icon(Icons.grid_view_rounded),
                              tooltip: 'Visualização Grade',
                            ),
                             IconButton(
                              onPressed: () {}, 
                              icon: const Icon(Icons.list_rounded, color: AppColors.primary),
                              tooltip: 'Visualização Lista',
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                        decoration: InputDecoration(
                          hintText: 'Buscar por nome, código ou marca...',
                          prefixIcon: const Icon(Icons.search),
                          fillColor: Theme.of(context).scaffoldBackgroundColor,
                          border: OutlineInputBorder(
                             borderRadius: BorderRadius.circular(8),
                             borderSide: BorderSide.none
                          )
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    _FilterChip(label: 'Categoria', icon: Icons.keyboard_arrow_down),
                    const SizedBox(width: 8),
                    _FilterChip(label: 'Estoque', icon: Icons.filter_list),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () {}, 
                      icon: const Icon(Icons.grid_view_rounded),
                      tooltip: 'Visualização Grade',
                    ),
                     IconButton(
                      onPressed: () {}, 
                      icon: const Icon(Icons.list_rounded, color: AppColors.primary),
                      tooltip: 'Visualização Lista',
                    ),
                  ],
                );
              },
            ),
          ),
          
          const SizedBox(height: 24),


          // Product List from Firebase
          Expanded(
            child: Consumer(
              builder: (context, ref, child) {
                final productsAsync = ref.watch(productsStreamProvider);

                return productsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(child: Text('Erro ao carregar: $err')),
                   data: (products) {
                    final filteredProducts = products.where((p) {
                      final desc = p.description.toLowerCase();
                      final code = p.code.toLowerCase();
                      final brand = p.brand.toLowerCase();
                      return desc.contains(_searchQuery) || 
                             code.contains(_searchQuery) || 
                             brand.contains(_searchQuery);
                    }).toList();

                    if (filteredProducts.isEmpty) {
                      return const Center(child: Text('Nenhum produto encontrado.'));
                    }

                    return Container(
                      decoration: BoxDecoration(
                        color: isMobile ? Colors.transparent : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: isMobile ? null : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Table Header (Desktop only)
                          if (!isMobile)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: Theme.of(context).scaffoldBackgroundColor,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                              ),
                              child: const Row(
                                children: [
                                  Expanded(flex: 3, child: Text('Produto', style: TextStyle(fontWeight: FontWeight.bold))),
                                  Expanded(flex: 1, child: Text('Marca', style: TextStyle(fontWeight: FontWeight.bold))),
                                  Expanded(flex: 1, child: Text('Preço Venda', style: TextStyle(fontWeight: FontWeight.bold))),
                                  Expanded(flex: 1, child: Text('Estoque', style: TextStyle(fontWeight: FontWeight.bold))),
                                  Expanded(flex: 1, child: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                                  SizedBox(width: 80, child: Text('Ações', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                                ],
                              ),
                            ),
                          // Lazy loading list
                          Expanded(
                            child: ListView.separated(
                              itemCount: filteredProducts.length,
                              separatorBuilder: (context, index) => SizedBox(height: isMobile ? 12 : 1),
                              itemBuilder: (context, index) {
                                final product = filteredProducts[index];
                                final stock = product.quantity; 
                                final isOutOfStock = stock == 0;
                                
                                if (isMobile) {
                                  return _buildProductCard(context, product, ref);
                                }

                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  child: Row(
                                    children: [
                                      // Product Cell
                                      Expanded(
                                        flex: 3,
                                        child: Row(
                                          children: [
                                            _buildProductImage(product),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(product.description, style: const TextStyle(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                                                  Text(product.code, style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Brand
                                      Expanded(flex: 1, child: Text(product.brand, overflow: TextOverflow.ellipsis)),
                                      // Price
                                      Expanded(flex: 1, child: Text('R\$ ${product.totalPrice.toStringAsFixed(2)}')),
                                      // Stock
                                      Expanded(flex: 1, child: Text(stock.toString())),
                                      // Status
                                      Expanded(
                                        flex: 1,
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: _buildStatusBadge(isOutOfStock),
                                        ),
                                      ),
                                      // Actions
                                      SizedBox(
                                        width: 80,
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit_outlined, size: 18),
                                              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddProductPage(productToEdit: product))),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.search_rounded, size: 18, color: Colors.blue),
                                              tooltip: 'Pesquisar Preço no Mercado',
                                              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MarketBrowserPage(initialQuery: product.description))),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                                              onPressed: () => ref.read(productControllerProvider.notifier).deleteProduct(product.id),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }
            ),
          ),
          
          // Pagination (Mock)
          const SizedBox(height: 16),
          Consumer(
            builder: (context, ref, child) {
              final productsAsync = ref.watch(productsStreamProvider);
              return productsAsync.maybeWhen(
                data: (products) {
                  final filteredCount = products.where((p) {
                    final query = _searchQuery;
                    return p.description.toLowerCase().contains(query) || 
                           p.code.toLowerCase().contains(query) || 
                           p.brand.toLowerCase().contains(query);
                  }).length;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('Mostrando $filteredCount produtos'),
                      const SizedBox(width: 16),
                      IconButton(onPressed: null, icon: const Icon(Icons.chevron_left)),
                      IconButton(onPressed: null, icon: const Icon(Icons.chevron_right)),
                    ],
                  );
                },
                orElse: () => const SizedBox(),
              );
            },
          ),
        ],
      ),
    );
   },
  );
 }

  Widget _buildPopupMenuButton(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) => PopupMenuButton<String>(
        onSelected: (value) async {
          if (value == 'import_hayamax') {
            _showImportDialog(context);
          } else if (value == 'export_csv') {
            final products = await ref.read(productsStreamProvider.future);
            _exportToCsv(products);
          } else if (value == 'export_catalog') {
            _generateInventoryCatalog();
          } else if (value == 'clear_db') {
            _showDeleteAllDialog(context);
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'import_hayamax',
            child: Row(
              children: [
                Icon(Icons.picture_as_pdf, color: Colors.red),
                SizedBox(width: 8),
                Text('Importar PDF Hayamax'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'export_catalog',
            child: Row(
              children: [
                Icon(Icons.style, color: Colors.blue),
                SizedBox(width: 8),
                Text('Gerar Catálogo Completo'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'export_csv',
            child: Row(
              children: [
                Icon(Icons.download, color: Colors.green),
                SizedBox(width: 8),
                Text('Exportar CSV/Excel'),
              ],
            ),
          ),
          const PopupMenuDivider(),
          const PopupMenuItem(
            value: 'clear_db',
            child: Row(
              children: [
                Icon(Icons.delete_forever, color: Colors.red),
                SizedBox(width: 8),
                Text('Limpar Banco (Apagar Tudo)', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ],
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
          ),
          child: const Icon(Icons.more_vert),
        ),
      ),
    );
  }

  Widget _buildProductImage(Product product) {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: product.imageUrl != null && product.imageUrl!.isNotEmpty
        ? ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: product.imageUrl!,
              fit: BoxFit.cover,
              placeholder: (context, url) => const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
              errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 20),
            ),
          )
        : const Icon(Icons.music_note_rounded, color: AppColors.primary),
    );
  }

  Widget _buildStatusBadge(bool isOutOfStock) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isOutOfStock ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isOutOfStock ? 'Sem Estoque' : 'Ativo',
        style: TextStyle(fontSize: 11, color: isOutOfStock ? Colors.red : Colors.green, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product, WidgetRef ref) {
    final stock = product.quantity;
    final isOutOfStock = stock == 0;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _buildProductImage(product),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.description, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), overflow: TextOverflow.ellipsis),
                    Text('${product.brand} • ${product.code}', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                  ],
                ),
              ),
              PopupMenuButton(
                itemBuilder: (context) => [
                  PopupMenuItem(
                    child: const Text('Editar'),
                    onTap: () => Future.delayed(Duration.zero, () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddProductPage(productToEdit: product)))),
                  ),
                  PopupMenuItem(
                    child: const Row(
                      children: [
                        Icon(Icons.search_rounded, size: 18, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Pesquisar Mercado'),
                      ],
                    ),
                    onTap: () => Future.delayed(Duration.zero, () => Navigator.push(context, MaterialPageRoute(builder: (_) => MarketBrowserPage(initialQuery: product.description)))),
                  ),
                  PopupMenuItem(
                    child: const Text('Excluir', style: TextStyle(color: Colors.red)),
                    onTap: () => ref.read(productControllerProvider.notifier).deleteProduct(product.id),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Preço Venda', style: TextStyle(fontSize: 10, color: Colors.grey)),
                  Text('R\$ ${product.totalPrice.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Estoque', style: TextStyle(fontSize: 10, color: Colors.grey)),
                  Text(stock.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
              _buildStatusBadge(isOutOfStock),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _FilterChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Text(label),
          const SizedBox(width: 4),
          Icon(icon, size: 16, color: Colors.grey),
        ],
      ),
    );
  }
}
