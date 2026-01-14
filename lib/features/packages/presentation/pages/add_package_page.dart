
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/service_package.dart';
import '../providers/package_providers.dart';

class AddPackagePage extends ConsumerStatefulWidget {
  final ServicePackage? packageToEdit;
  const AddPackagePage({super.key, this.packageToEdit});

  @override
  ConsumerState<AddPackagePage> createState() => _AddPackagePageState();
}

class _AddPackagePageState extends ConsumerState<AddPackagePage> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  
  bool _isRecurring = false;
  String _frequency = 'MONTHLY'; // 'MONTHLY', 'YEARLY'

  @override
  void initState() {
    super.initState();
    if (widget.packageToEdit != null) {
       final p = widget.packageToEdit!;
       _nameController.text = p.name;
       _descriptionController.text = p.description;
       _priceController.text = p.price.toString();
       _isRecurring = p.isRecurring;
       _frequency = p.frequency;
       if (_frequency == 'ONE_TIME' && _isRecurring) _frequency = 'MONTHLY';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.packageToEdit != null ? 'Editar Pacote' : 'Novo Pacote'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
           constraints: const BoxConstraints(maxWidth: 800),
           child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Detalhes do Pacote',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _buildTextField(
                        label: 'Nome do Pacote',
                        controller: _nameController,
                        icon: Icons.inventory_2,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Descrição',
                        controller: _descriptionController,
                        icon: Icons.description,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              label: 'Preço (R\$)',
                              controller: _priceController,
                              icon: Icons.attach_money,
                              isNumeric: true,
                            ),
                          ),
                          const SizedBox(width: 32),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CheckboxListTile(
                                  title: const Text('Recorrente (Assinatura)'),
                                  value: _isRecurring,
                                  onChanged: (v) => setState(() => _isRecurring = v ?? false),
                                  contentPadding: EdgeInsets.zero,
                                ),
                                if (_isRecurring) ...[
                                  const SizedBox(height: 8),
                                  DropdownButtonFormField<String>(
                                    initialValue: _frequency,
                                    decoration: const InputDecoration(
                                      labelText: 'Frequência',
                                      border: OutlineInputBorder(),
                                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                    items: const [
                                      DropdownMenuItem(value: 'MONTHLY', child: Text('Mensal')),
                                      DropdownMenuItem(value: 'YEARLY', child: Text('Anual')),
                                    ],
                                    onChanged: (v) => setState(() => _frequency = v!),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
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
                         final state = ref.watch(packageControllerProvider);
                         return ElevatedButton.icon(
                            onPressed: state.isLoading ? null : () async {
                               if (_formKey.currentState!.validate()) {
                                  final package = ServicePackage(
                                    id: widget.packageToEdit?.id ?? const Uuid().v4(),
                                    name: _nameController.text,
                                    description: _descriptionController.text,
                                    price: double.tryParse(_priceController.text) ?? 0.0,
                                    isRecurring: _isRecurring,
                                    frequency: _isRecurring ? _frequency : 'ONE_TIME',
                                    createdAt: widget.packageToEdit?.createdAt ?? DateTime.now(),
                                  );

                                  if (widget.packageToEdit != null) {
                                    await ref.read(packageControllerProvider.notifier).updatePackage(package);
                                  } else {
                                    await ref.read(packageControllerProvider.notifier).createPackage(package);
                                  }

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(widget.packageToEdit != null ? 'Pacote atualizado!' : 'Pacote criado!')),
                                    );
                                    Navigator.pop(context);
                                  }
                               }
                            },
                            icon: state.isLoading 
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.check),
                            label: Text(state.isLoading ? 'Salvando...' : 'Salvar Pacote'),
                         );
                      }
                    ),
                  ],
                ),
              ],
            ),
           ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool isNumeric = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
      inputFormatters: isNumeric ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))] : [],
      maxLines: maxLines,
      validator: (value) => value == null || value.isEmpty ? 'Obrigatório' : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
