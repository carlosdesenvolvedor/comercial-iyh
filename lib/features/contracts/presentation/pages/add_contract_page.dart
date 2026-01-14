
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/contract_entity.dart';
import '../providers/contract_providers.dart';
import '../../../clients/presentation/providers/client_providers.dart';

class AddContractPage extends ConsumerStatefulWidget {
  final ContractEntity? contractToEdit;

  const AddContractPage({super.key, this.contractToEdit});

  @override
  ConsumerState<AddContractPage> createState() => _AddContractPageState();
}

class _AddContractPageState extends ConsumerState<AddContractPage> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late TextEditingController _valueController;
  
  String? _selectedClientId;
  String _selectedClientName = '';
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  String _status = 'PENDING';

  @override
  void initState() {
    super.initState();
    final c = widget.contractToEdit;
    _titleController = TextEditingController(text: c?.title ?? '');
    _contentController = TextEditingController(text: c?.content ?? _defaultTemplate());
    _valueController = TextEditingController(text: c?.value.toStringAsFixed(2) ?? '0.00');
    
    if (c != null) {
      _selectedClientId = c.clientId;
      _selectedClientName = c.clientName;
      _startDate = c.startDate;
      _endDate = c.endDate;
      _status = c.status;
    }
  }

  String _defaultTemplate() {
    return '''CONTRATO DE PRESTAÇÃO DE SERVIÇOS DE REPOSIÇÃO DE ESTOQUE E FORNECIMENTO DE PRODUTOS MUSICAIS EM CONSIGNAÇÃO

Pelo presente instrumento particular, as partes abaixo identificadas:

CONTRATADA
Razão Social: 55.517.646 GILMAR TOMAZ DE AQUINO FILHO
Nome Fantasia: IYH – In Your Hands
CNPJ: 55.517.646/0001-32
Endereço: [ENDEREÇO DA CONTRATADA]
Cidade/Estado: São José dos Pinhais – PR

CONTRATANTE
Razão Social: [RAZÃO SOCIAL]
CNPJ: [CNPJ]
Endereço: [ENDEREÇO COMPLETO]
Cidade/Estado: [CIDADE/UF]

Têm entre si justo e contratado o que segue:

CLÁUSULA 1 – DO OBJETO
O presente contrato tem como objeto a prestação de serviços de reposição de estoque, bem como o fornecimento de produtos musicais em regime de consignação, conforme condições acordadas em orçamento e conversa comercial realizada entre as partes.

CLÁUSULA 2 – DO MODELO DE FORNECIMENTO E PRAZOS
2.1. Após a contratação, prazo de até 10 dias corridos para o fornecimento inicial.
2.2. Período de utilização de 25 dias corridos.
2.3. Encerrado o período, fechamento e apuração de vendas.
2.4 Após o fechamento, repasse via PIX do valor TOTAL de custo dos vendidos.
2.5. Reposição em até 5 dias úteis após o fechamento.
2.6. Novo ciclo de 25 dias inicia-se após a reposição.

CLÁUSULA 3 – DA FREQUÊNCIA E CONTROLE DE ESTOQUE
3.1. Frequência: []
3.2. Controle via Sistema Web (prazo 2 dias para registro) ou Integração via API.

CLÁUSULA 4 – DAS RESPONSABILIDADES DA CONTRATADA
Garantir o fluxo de produtos e informar sobre os fechamentos de período.

CLÁUSULA 5 – DAS RESPONSABILIDADES DA CONTRATANTE
Receber produtos em dia, informar vendas em 2 dias e repassar valores de custo.

CLÁUSULA 6 – DO REGIME DE CONSIGNAÇÃO
Entrega pela contratada. Danos e extravios são considerados venda.

CLÁUSULA 7 – DOS VALORES E PAGAMENTOS
Parcela única ou cartão até 12x. Atrasos superiores a 7 dias geram multa.

CLÁUSULA 8 – DO PRAZO E VIGÊNCIA
Vigência de [] meses.

CLÁUSULA 9 – DA RESCISÃO
Aviso prévio de 40 dias úteis. Carência inicial de 30 dias. Multa de 10% do valor total.

CLÁUSULA 10 – DO CASO FORTUITO E FORÇA MAIOR
Até 30 dias para regularizar a reposição.

CLÁUSULA 11 – DA CONFIDENCIALIDADE
Sigilo sobre valores e modelo de negócio.

CLÁUSULA 12 – DA NÃO CONCORRÊNCIA
Veto à cópia ou reprodução do modelo de negócio.

CLÁUSULA 13 – DA PROPRIEDADE INTELECTUAL
Sistemas e materiais são propriedade exclusiva da contratada.

CLÁUSULA 14 – DAS PENALIDADES
Descumprimento acarreta multa de 10% do valor total do contrato.

CLÁUSULA 15 – DAS DISPOSIÇÕES GERAIS
Tolerância não implica renúncia. Vedada a cessão a terceiros.

CLÁUSULA 16 – DO FORO
Eleito o foro de São José dos Pinhais – PR.

Assinam o presente instrumento:
Contratante: ________________________
Contratada: ________________________
''';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.contractToEdit == null ? 'Novo Contrato' : 'Editar Contrato'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Client Selector
              Consumer(
                builder: (context, ref, _) {
                  final clientsAsync = ref.watch(clientsStreamProvider);
                  return clientsAsync.when(
                    data: (clients) {
                      return DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: _selectedClientId,
                        decoration: const InputDecoration(
                          labelText: 'Cliente',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                        items: clients.map((c) {
                          return DropdownMenuItem(
                            value: c.id,
                            child: Text(
                              c.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedClientId = value;
                            _selectedClientName = clients.firstWhere((c) => c.id == value).name;
                          });
                        },
                        validator: (v) => v == null ? 'Selecione um cliente' : null,
                      );
                    },
                    loading: () => const LinearProgressIndicator(),
                    error: (e, s) => Text('Erro ao carregar clientes: $e'),
                  );
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Título do Contrato',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Informe o título' : null,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _valueController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Valor (R\$)',
                        prefixIcon: Icon(Icons.attach_money),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _status,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'PENDING', child: Text('Pendente')),
                        DropdownMenuItem(value: 'FINALIZED', child: Text('Finalizado')),
                        DropdownMenuItem(value: 'SIGNED', child: Text('Assinado')),
                      ],
                      onChanged: (v) => setState(() => _status = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Dates
              Row(
                children: [
                   Expanded(
                    child: InkWell(
                      onTap: () async {
                        final date = await showDatePicker(context: context, firstDate: DateTime(2000), lastDate: DateTime(2100), initialDate: _startDate);
                        if (date != null) setState(() => _startDate = date);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Data Início', border: OutlineInputBorder(), prefixIcon: Icon(Icons.calendar_today)),
                        child: Text(DateFormat('dd/MM/yyyy').format(_startDate)),
                      ),
                    ),
                   ),
                   const SizedBox(width: 16),
                   Expanded(
                    child: InkWell(
                      onTap: () async {
                        final date = await showDatePicker(context: context, firstDate: DateTime(2000), lastDate: DateTime(2100), initialDate: _endDate ?? DateTime.now());
                        if (date != null) setState(() => _endDate = date);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Data Fim (Opcional)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.event)),
                        child: Text(_endDate != null ? DateFormat('dd/MM/yyyy').format(_endDate!) : 'Indefinido'),
                      ),
                    ),
                   ),
                ],
              ),
              const SizedBox(height: 24),

              const Text('Termos e Cláusulas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _contentController,
                maxLines: 20,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Digite o conteúdo do contrato aqui...',
                ),
                validator: (v) => v!.isEmpty ? 'O conteúdo não pode estar vazio' : null,
              ),

              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveContract,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Salvar Contrato'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveContract() async {
    if (!_formKey.currentState!.validate()) return;

    final contract = ContractEntity(
      id: widget.contractToEdit?.id ?? const Uuid().v4(),
      clientId: _selectedClientId!,
      clientName: _selectedClientName,
      title: _titleController.text,
      content: _contentController.text,
      value: double.tryParse(_valueController.text.replaceAll(',', '.')) ?? 0.0,
      status: _status,
      startDate: _startDate,
      endDate: _endDate,
      createdAt: widget.contractToEdit?.createdAt ?? DateTime.now(),
      signedAt: _status == 'SIGNED' && widget.contractToEdit?.status != 'SIGNED' ? DateTime.now() : widget.contractToEdit?.signedAt,
    );

    try {
      if (widget.contractToEdit == null) {
        await ref.read(contractControllerProvider.notifier).createContract(contract);
      } else {
        await ref.read(contractControllerProvider.notifier).updateContract(contract);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    }
  }
}
