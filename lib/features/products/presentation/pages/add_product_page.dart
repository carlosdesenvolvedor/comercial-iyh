
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../domain/entities/product.dart';
import '../providers/product_providers.dart';
import '../../../suppliers/presentation/providers/supplier_providers.dart';
import '../../../../../core/services/ai_service.dart';
import '../../../../../core/services/image_upload_service.dart';
import 'package:file_picker/file_picker.dart';

class AddProductPage extends ConsumerStatefulWidget {
  final Product? productToEdit;
  const AddProductPage({super.key, this.productToEdit});

  @override
  ConsumerState<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends ConsumerState<AddProductPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _codeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _marginController = TextEditingController();
  final _totalPriceController = TextEditingController();
  final _quantityController = TextEditingController(text: '0');
  
  String _selectedCategory = 'Eletrônicos';
  final List<String> _categories = ['Eletrônicos', 'Móveis', 'Serviços', 'Acessórios'];
  String? _selectedSupplierId;

  // AI State
  bool _isAiLoading = false;
  
  // Image State
  String? _imageUrl;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    if (widget.productToEdit != null) {
      final p = widget.productToEdit!;
      _codeController.text = p.code;
      _descriptionController.text = p.description;
      _brandController.text = p.brand;
      _modelController.text = p.model;
      _costPriceController.text = p.costPrice.toString();
      _marginController.text = p.margin.toString();
      _totalPriceController.text = p.totalPrice.toString();
      _quantityController.text = p.quantity.toString();
      if (_categories.contains(p.category)) {
        _selectedCategory = p.category;
      } else {
          _categories.add(p.category);
          _selectedCategory = p.category;
       }
       _selectedSupplierId = p.supplierId != 'DEFAULT' ? p.supplierId : null;
       _imageUrl = p.imageUrl;
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _descriptionController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _costPriceController.dispose();
    _marginController.dispose();
    _totalPriceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _calculateTotal() {
    final cost = double.tryParse(_costPriceController.text) ?? 0.0;
    final margin = double.tryParse(_marginController.text) ?? 0.0;
    
    if (cost > 0 || margin > 0) {
      final total = cost + margin;
      _totalPriceController.text = total.toStringAsFixed(2);
    }
  }

  Future<void> _fetchAiSuggestion(WidgetRef ref) async {
      final description = _descriptionController.text;
      if (description.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Digite uma descrição para usar a IA.')));
        return;
      }

      setState(() => _isAiLoading = true);
      
      final price = await ref.read(aiServiceProvider).getPriceSuggestion(description);
      
      setState(() => _isAiLoading = false);

      if (price != null) {
          final cost = double.tryParse(_costPriceController.text) ?? 0.0;
          
          if (cost > 0) {
             final margin = price - cost;
             _marginController.text = margin.toStringAsFixed(2);
             _calculateTotal();
          } else {
             // If no cost is set, we assume the suggestion is the total price
             // and set margin as the full price (Cost 0) or ask user?
             // For now, let's just set Total Price and user adjusts cost
             _totalPriceController.text = price.toStringAsFixed(2);
             _marginController.text = price.toStringAsFixed(2); // Assuming Cost 0
             _costPriceController.text = '0.00';
          }
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sugestão IA aplicada: R\$ ${price.toStringAsFixed(2)}')));
          }
      } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sem sugestão disponível da IA.')));
          }
      }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productToEdit != null ? 'Editar Produto' : 'Novo Produto'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cadastrar Novo Item',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Preencha as informações do produto abaixo.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),

              if (isMobile) 
                Column(
                  children: [
                    _buildImagePicker(context),
                    const SizedBox(height: 24),
                    _buildFormContent(isMobile),
                  ],
                )
              else 
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: _buildImagePicker(context),
                    ),
                    const SizedBox(width: 32),
                    Expanded(
                      flex: 2,
                      child: _buildFormContent(isMobile),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker(BuildContext context) {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.withOpacity(0.2),
          style: BorderStyle.solid,
        ),
      ),
      child: InkWell(
        onTap: _isUploading ? null : () async {
          final result = await FilePicker.platform.pickFiles(
            type: FileType.image,
            withData: true,
          );
          
          if (result != null && result.files.first.bytes != null) {
            setState(() => _isUploading = true);
            final url = await ref.read(imageUploadServiceProvider).uploadImage(
              result.files.first.bytes!,
            );
            setState(() {
              _imageUrl = url;
              _isUploading = false;
            });
          }
        },
        child: _imageUrl != null 
          ? Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    _imageUrl!, 
                    width: double.infinity, 
                    height: 250, 
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => setState(() => _imageUrl = null),
                    ),
                  ),
                ),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isUploading)
                  const CircularProgressIndicator()
                else ...[
                  Icon(Icons.cloud_upload_outlined, 
                    size: 48, 
                    color: AppColors.primary
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Clique para enviar imagem do produto',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ]
              ],
            ),
      ),
    );
  }

  Widget _buildFormContent(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildResponsiveRow(
            isMobile: isMobile,
            children: [
              _buildTextField(
                label: 'Código SKU',
                controller: _codeController,
                icon: Icons.qr_code,
              ),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Descrição do Produto',
            controller: _descriptionController,
            icon: Icons.edit_note,
          ),
          const SizedBox(height: 16),
          _buildResponsiveRow(
            isMobile: isMobile,
            children: [
              _buildTextField(
                label: 'Marca',
                controller: _brandController,
                icon: Icons.branding_watermark,
              ),
              _buildTextField(
                label: 'Modelo',
                controller: _modelController,
                icon: Icons.devices,
              ),
              _buildTextField(
                label: 'Qtd. Estoque',
                controller: _quantityController,
                icon: Icons.inventory,
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Consumer(
            builder: (context, ref, child) {
              final suppliersAsync = ref.watch(suppliersStreamProvider);
              return suppliersAsync.when(
                data: (suppliers) {
                  final bool exists = suppliers.any((s) => s.id == _selectedSupplierId);
                  return DropdownButtonFormField<String>(
                    value: exists ? _selectedSupplierId : null,
                    decoration: const InputDecoration(
                      labelText: 'Fornecedor',
                      prefixIcon: Icon(Icons.local_shipping_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: suppliers.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
                    onChanged: (v) => setState(() => _selectedSupplierId = v),
                    validator: (value) => null,
                  );
                },
                loading: () => const LinearProgressIndicator(),
                error: (e, s) => Text('Erro ao carregar fornecedores: $e'),
              );
            },
          ),
          const Divider(height: 48),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Precificação',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Consumer(
                builder: (context, ref, _) {
                  return TextButton.icon(
                    onPressed: _isAiLoading ? null : () => _fetchAiSuggestion(ref),
                    icon: _isAiLoading 
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) 
                      : const Icon(Icons.auto_awesome, color: Colors.purple),
                    label: Text(isMobile ? 'IA' : 'Sugestão IA', style: const TextStyle(color: Colors.purple)),
                  );
                }
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildResponsiveRow(
            isMobile: isMobile,
            children: [
              _buildTextField(
                label: 'Preço Custo (R\$)',
                controller: _costPriceController,
                icon: Icons.attach_money,
                keyboardType: TextInputType.number,
                onChanged: (_) => _calculateTotal(),
              ),
              _buildTextField(
                label: 'Margem (R\$)',
                controller: _marginController,
                icon: Icons.monetization_on_outlined,
                keyboardType: TextInputType.number,
                onChanged: (_) => _calculateTotal(),
              ),
              _buildTextField(
                label: 'Preço Venda (R\$)',
                controller: _totalPriceController,
                icon: Icons.monetization_on,
                readOnly: true,
              ),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              const SizedBox(width: 16),
              Consumer(
                builder: (context, ref, child) {
                  final state = ref.watch(productControllerProvider);
                  return ElevatedButton.icon(
                    onPressed: state.isLoading ? null : () async {
                      if (_formKey.currentState!.validate()) {
                        final cost = double.tryParse(_costPriceController.text) ?? 0.0;
                        final margin = double.tryParse(_marginController.text) ?? 0.0;
                        final total = double.tryParse(_totalPriceController.text) ?? 0.0;
                        
                        final newProduct = Product(
                          id: widget.productToEdit?.id ?? const Uuid().v4(),
                          code: _codeController.text,
                          description: _descriptionController.text,
                          brand: _brandController.text,
                          model: _modelController.text,
                          costPrice: cost,
                          margin: margin,
                          totalPrice: total,
                          marketAverage: widget.productToEdit?.marketAverage ?? 0.0,
                          expectedProfit: total - cost,
                          category: _selectedCategory,
                          supplierId: _selectedSupplierId ?? 'DEFAULT',
                          quantity: double.tryParse(_quantityController.text) ?? 0.0,
                          imageUrl: _imageUrl,
                        );

                        if (widget.productToEdit != null) {
                           await ref.read(productControllerProvider.notifier).updateProduct(newProduct);
                        } else {
                           await ref.read(productControllerProvider.notifier).addProduct(newProduct);
                        }

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(widget.productToEdit != null ? 'Produto atualizado!' : 'Produto salvo com sucesso!')),
                          );
                          Navigator.pop(context);
                        }
                      }
                    },
                    icon: state.isLoading 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.check),
                    label: Text(state.isLoading ? 'Salvando...' : 'Salvar Produto'),
                  );
                }
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveRow({required List<Widget> children, required bool isMobile}) {
    if (isMobile) {
      return Column(
        children: children.map((c) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: c,
        )).toList(),
      );
    }
    return Row(
      children: children.map((c) => Expanded(
        child: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: c,
        ),
      )).toList(),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
    bool readOnly = false,
    Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: keyboardType,
      onChanged: onChanged,
      validator: (value) => null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
