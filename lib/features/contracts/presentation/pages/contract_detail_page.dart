
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import '../../../../core/services/pdf_service.dart';
import '../../domain/entities/contract_entity.dart';
import '../providers/contract_providers.dart';
import 'add_contract_page.dart';

class ContractDetailPage extends ConsumerWidget {
  final ContractEntity contract;

  const ContractDetailPage({super.key, required this.contract});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do Contrato'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () async {
               await Printing.layoutPdf(
                  onLayout: (format) => PdfService().generateContractPdf(contract),
                );
            },
            tooltip: 'Imprimir PDF',
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
               Navigator.push(context, MaterialPageRoute(builder: (_) => AddContractPage(contractToEdit: contract))).then((_) {
                 // The stream provider auto-updates the list, but for detail page to update if we popped back here...
                 // Actually this page receives the entity in constructor, so it won't update automatically if edited.
                 // We should probably rely on a stream provider for single item or just accept that we go back to list.
                 // For now, simple standard flow: edit goes to another page, on save it pops. This page remains stale unless we close it too or listen to stream.
                 // Best UX for now without complex provider setup: pop this page too or use riverpod to fetch single.
                 Navigator.pop(context); 
               });
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Excluir Contrato?'),
                  content: const Text('Esta ação não pode ser desfeita.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir')),
                  ],
                ),
              );

              if (confirm == true) {
                await ref.read(contractControllerProvider.notifier).deleteContract(contract.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
               BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
            ]
          ),
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  contract.title,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 32),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfo('Cliente', contract.clientName),
                  _buildInfo('Valor', NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(contract.value)),
                  _buildInfo('Status', _getStatusLabel(contract.status)),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(),
               const SizedBox(height: 24),
               Text(
                 contract.content,
                 style: const TextStyle(fontSize: 16, height: 1.5),
               ),
               const SizedBox(height: 48),
               
               Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       const Text('Início:', style: TextStyle(color: Colors.grey)),
                       Text(DateFormat('dd/MM/yyyy').format(contract.startDate)),
                     ],
                   ),
                   if (contract.endDate != null)
                      Column(
                       crossAxisAlignment: CrossAxisAlignment.end,
                       children: [
                         const Text('Fim:', style: TextStyle(color: Colors.grey)),
                         Text(DateFormat('dd/MM/yyyy').format(contract.endDate!)),
                       ],
                     ),
                 ],
               )
            ],
          ),
        ),
      ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'PENDING': return 'Pendente';
      case 'FINALIZED': return 'Finalizado';
      case 'SIGNED': return 'Assinado';
      default: return status;
    }
  }
  
  Widget _buildInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
