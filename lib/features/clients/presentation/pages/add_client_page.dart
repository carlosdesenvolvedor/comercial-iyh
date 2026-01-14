
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/client.dart';
import '../providers/client_providers.dart';

import '../../../../../core/services/cep_service.dart';

class AddClientPage extends ConsumerStatefulWidget {
  final Client? clientToEdit;
  const AddClientPage({super.key, this.clientToEdit});

  @override
  ConsumerState<AddClientPage> createState() => _AddClientPageState();
}

class _AddClientPageState extends ConsumerState<AddClientPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Client Info Controllers
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _cnpjController = TextEditingController();
  final _emailController = TextEditingController();
  final _contactPersonController = TextEditingController();

  // Address Controllers
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.clientToEdit != null) {
      final c = widget.clientToEdit!;
      _codeController.text = c.code;
      _nameController.text = c.name;
      _cnpjController.text = c.cnpj;
      _emailController.text = c.email;
      _contactPersonController.text = c.contactPerson;
      
      _streetController.text = c.address.street;
      _cityController.text = c.address.city;
      _stateController.text = c.address.state;
      _zipController.text = c.address.zip;
    } else {
      // Auto-generate code for new client
      _codeController.text = 'CLI${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _cnpjController.dispose();
    _emailController.dispose();
    _contactPersonController.dispose();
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
        title: Text(widget.clientToEdit != null ? 'Editar Cliente' : 'Novo Cliente'),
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
                'Dados da Empresa',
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
                            label: 'Email Corporativo',
                            controller: _emailController,
                            icon: Icons.email,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      label: 'Pessoa de Contato',
                      controller: _contactPersonController,
                      icon: Icons.person,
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
                      final state = ref.watch(clientControllerProvider);
                      return ElevatedButton.icon(
                        onPressed: state.isLoading ? null : () async {
                          if (_formKey.currentState!.validate()) {
                            final address = ClientAddress(
                              street: _streetController.text,
                              city: _cityController.text,
                              state: _stateController.text,
                              zip: _zipController.text,
                            );

                            final newClient = Client(
                              id: widget.clientToEdit?.id ?? const Uuid().v4(),
                              code: _codeController.text,
                              name: _nameController.text,
                              cnpj: _cnpjController.text,
                              email: _emailController.text,
                              contactPerson: _contactPersonController.text,
                              address: address,
                              createdAt: widget.clientToEdit?.createdAt, 
                              // createdAt logic handled in repo or preserved if edit
                            );

                            if (widget.clientToEdit != null) {
                                await ref.read(clientControllerProvider.notifier).updateClient(newClient);
                            } else {
                                await ref.read(clientControllerProvider.notifier).addClient(newClient);
                            }

                            // Check failure
                            final newState = ref.read(clientControllerProvider);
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
                                  SnackBar(content: Text(widget.clientToEdit != null ? 'Cliente atualizado!' : 'Cliente salvo com sucesso!')),
                                );
                                Navigator.pop(context);
                              }
                            }
                          }
                        },
                        icon: state.isLoading 
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Icon(Icons.check),
                        label: Text(state.isLoading ? 'Salvando...' : 'Salvar Cliente'),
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
          // Focus on street to complete number if needed, or just refresh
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
    void Function(String)? onChanged,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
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
