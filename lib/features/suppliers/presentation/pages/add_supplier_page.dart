
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/supplier.dart';
import '../providers/supplier_providers.dart';

import '../../../../../core/services/cep_service.dart';

class AddSupplierPage extends ConsumerStatefulWidget {
  final Supplier? supplierToEdit;
  const AddSupplierPage({super.key, this.supplierToEdit});

  @override
  ConsumerState<AddSupplierPage> createState() => _AddSupplierPageState();
}

class _AddSupplierPageState extends ConsumerState<AddSupplierPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Supplier Info Controllers
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _cnpjController = TextEditingController();
  final _emailController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _minOrderController = TextEditingController(text: '0.00');

  // Address Controllers
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.supplierToEdit != null) {
      final s = widget.supplierToEdit!;
      _codeController.text = s.code;
      _nameController.text = s.name;
      _cnpjController.text = s.cnpj;
      _emailController.text = s.email;
      _contactPersonController.text = s.contactPerson;
      _minOrderController.text = s.minOrderValue.toString();
      
      _streetController.text = s.address.street;
      _cityController.text = s.address.city;
      _stateController.text = s.address.state;
      _zipController.text = s.address.zip;
    } else {
      _codeController.text = 'FOR${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _cnpjController.dispose();
    _emailController.dispose();
    _contactPersonController.dispose();
    _minOrderController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.supplierToEdit != null ? 'Editar Fornecedor' : 'Novo Fornecedor'),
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
                'Dados do Fornecedor',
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
                    Row(
                      children: [
                         Expanded(
                          flex: 1,
                          child: _buildTextField(
                            label: 'Código',
                            controller: _codeController,
                            icon: Icons.qr_code,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 3,
                          child: _buildTextField(
                            label: 'Razão Social / Nome',
                            controller: _nameController,
                            icon: Icons.business,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            label: 'CNPJ',
                            controller: _cnpjController,
                            icon: Icons.badge,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(
                            label: 'Email Comercial',
                            controller: _emailController,
                            icon: Icons.email,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                         Expanded(
                          child: _buildTextField(
                            label: 'Pessoa de Contato',
                            controller: _contactPersonController,
                            icon: Icons.person,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(
                            label: 'Pedido Mínimo (R\$)',
                            controller: _minOrderController,
                            icon: Icons.attach_money,
                            isNumeric: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              Text(
                'Endereço',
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
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            label: 'CEP',
                            controller: _zipController,
                            icon: Icons.local_post_office,
                            onChanged: (value) {
                               if (value.replaceAll(RegExp(r'\D'), '').length == 8) {
                                  _searchCep(value);
                               }
                            },
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.search),
                              onPressed: () => _searchCep(_zipController.text),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      label: 'Logradouro (Rua, Nº)',
                      controller: _streetController,
                      icon: Icons.map,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _buildTextField(
                            label: 'Cidade',
                            controller: _cityController,
                            icon: Icons.location_city,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(
                            label: 'Estado (UF)',
                            controller: _stateController,
                            icon: Icons.flag,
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
                      final state = ref.watch(supplierControllerProvider);
                      return ElevatedButton.icon(
                        onPressed: state.isLoading ? null : () async {
                          if (_formKey.currentState!.validate()) {
                            final address = SupplierAddress(
                              street: _streetController.text,
                              city: _cityController.text,
                              state: _stateController.text,
                              zip: _zipController.text,
                            );

                            final newSupplier = Supplier(
                              id: widget.supplierToEdit?.id ?? const Uuid().v4(),
                              code: _codeController.text,
                              name: _nameController.text,
                              cnpj: _cnpjController.text,
                              email: _emailController.text,
                              contactPerson: _contactPersonController.text,
                              minOrderValue: double.tryParse(_minOrderController.text) ?? 0.0,
                              address: address,
                              createdAt: widget.supplierToEdit?.createdAt,
                            );

                            if (widget.supplierToEdit != null) {
                                await ref.read(supplierControllerProvider.notifier).updateSupplier(newSupplier);
                            } else {
                                await ref.read(supplierControllerProvider.notifier).addSupplier(newSupplier);
                            }

                            final newState = ref.read(supplierControllerProvider);
                            if (context.mounted) {
                              if (newState.hasError) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Erro ao salvar: ${newState.error}'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(widget.supplierToEdit != null ? 'Fornecedor atualizado!' : 'Fornecedor salvo com sucesso!')),
                                );
                                Navigator.pop(context);
                              }
                            }
                          }
                        },
                        icon: state.isLoading 
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Icon(Icons.check),
                        label: Text(state.isLoading ? 'Salvando...' : 'Salvar Fornecedor'),
                      );
                    }
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _searchCep(String cep) async {
    final cleanCep = cep.replaceAll(RegExp(r'\D'), '');
    if (cleanCep.length != 8) return;

    final data = await CepService.fetchAddress(cleanCep);
    if (data != null) {
      if (mounted) {
        setState(() {
          _streetController.text = data['logradouro'] ?? '';
          _cityController.text = data['localidade'] ?? '';
          _stateController.text = data['uf'] ?? '';
        });
      }
    } else {
       if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('CEP não encontrado.')),
         );
      }
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool isNumeric = false,
    void Function(String)? onChanged,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
      inputFormatters: isNumeric ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))] : [],
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Obrigatório';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
