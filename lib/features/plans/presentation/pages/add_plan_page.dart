
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:sistema_iyh/features/products/presentation/providers/product_providers.dart';
import '../../domain/entities/plan_entity.dart';
import '../providers/plan_providers.dart';

class AddPlanPage extends ConsumerStatefulWidget {
  final PlanEntity? planToEdit;

  const AddPlanPage({super.key, this.planToEdit});

  @override
  ConsumerState<AddPlanPage> createState() => _AddPlanPageState();
}

class _AddPlanPageState extends ConsumerState<AddPlanPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _catalogSubtitleController;
  late TextEditingController _valueController;
  late List<String> _selectedProductIds;
  late Map<String, int> _selectedProductQuantities;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final p = widget.planToEdit;
    _nameController = TextEditingController(text: p?.name ?? '');
    _descriptionController = TextEditingController(text: p?.description ?? '');
    _catalogSubtitleController = TextEditingController(text: p?.catalogSubtitle ?? '');
    _valueController = TextEditingController(text: p?.value.toStringAsFixed(2) ?? '0.00');
    _selectedProductIds = List<String>.from(p?.productIds ?? []);
    _selectedProductQuantities = Map<String, int>.from(p?.productQuantities ?? {});
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.planToEdit == null ? 'Novo Plano' : 'Editar Plano'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nome do Plano',
                  prefixIcon: Icon(Icons.label),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Informe o nome' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _valueController,
                 keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Valor (R\$)',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                  helperText: 'Valor padrão para este pacote/plano'
                ),
                validator: (v) => v!.isEmpty ? 'Informe o valor' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _catalogSubtitleController,
                decoration: const InputDecoration(
                  labelText: 'Subtítulo do Catálogo (ex: Kit Iniciante!)',
                  prefixIcon: Icon(Icons.subtitles_outlined),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),
              const Text(
                'Selecionar Produtos para o Plano',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              
              // Product Search
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Buscar produtos...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
              ),
              const SizedBox(height: 12),

              // Product List
              productsAsync.when(
                data: (products) {
                  final filtered = products.where((p) => 
                    p.description.toLowerCase().contains(_searchQuery) ||
                    p.code.toLowerCase().contains(_searchQuery)
                  ).toList();

                  return Container(
                    height: 300,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.withOpacity(0.3)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (ctx, index) {
                        final p = filtered[index];
                        final isSelected = _selectedProductIds.contains(p.id);
                        final quantity = _selectedProductQuantities[p.id] ?? 1;

                        return ListTile(
                          title: Text(p.description),
                          subtitle: Text('Cód: ${p.code}'),
                          leading: Checkbox(
                            value: isSelected,
                            onChanged: (val) {
                              setState(() {
                                if (val == true) {
                                  _selectedProductIds.add(p.id);
                                  _selectedProductQuantities[p.id] = 1;
                                } else {
                                  _selectedProductIds.remove(p.id);
                                  _selectedProductQuantities.remove(p.id);
                                }
                              });
                            },
                          ),
                          trailing: isSelected 
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline),
                                    onPressed: quantity > 1 
                                      ? () => setState(() => _selectedProductQuantities[p.id] = quantity - 1)
                                      : null,
                                  ),
                                  Text('$quantity', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () => setState(() => _selectedProductQuantities[p.id] = quantity + 1),
                                  ),
                                ],
                              )
                            : null,
                        );
                      },
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, s) => Text('Erro ao carregar produtos: $e'),
              ),

              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _savePlan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Salvar Plano'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _savePlan() async {
    if (!_formKey.currentState!.validate()) return;

    final plan = PlanEntity(
      id: widget.planToEdit?.id ?? const Uuid().v4(),
      name: _nameController.text,
      description: _descriptionController.text,
      catalogSubtitle: _catalogSubtitleController.text,
      value: double.tryParse(_valueController.text.replaceAll(',', '.')) ?? 0.0,
      productIds: _selectedProductIds,
      productQuantities: _selectedProductQuantities,
      createdAt: widget.planToEdit?.createdAt ?? DateTime.now(),
    );

    try {
      if (widget.planToEdit == null) {
        await ref.read(planControllerProvider.notifier).createPlan(plan);
      } else {
        await ref.read(planControllerProvider.notifier).updatePlan(plan);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    }
  }
}
