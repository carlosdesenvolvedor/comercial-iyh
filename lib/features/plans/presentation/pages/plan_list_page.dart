import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/plan_providers.dart';
import '../providers/catalog_branding_providers.dart';
import 'add_plan_page.dart';
import 'catalog_editor_page.dart';
import 'package:sistema_iyh/features/products/presentation/providers/product_providers.dart';
import 'package:sistema_iyh/core/utils/plan_printer.dart';
import '../../domain/entities/catalog_branding.dart';
import '../../domain/entities/plan_entity.dart';
import '../../../../core/utils/catalog_printer.dart';

class PlanListPage extends ConsumerWidget {
  const PlanListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plansAsync = ref.watch(plansStreamProvider);
    final productsAsync = ref.watch(productsStreamProvider);
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        
        return Padding(
          padding: EdgeInsets.all(isMobile ? 16.0 : 24.0),
          child: Column(
            children: [
              if (isMobile)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Planos e Pacotes',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildHeaderButton(
                          onPressed: () => _handlePrintFullCatalog(context, ref, plansAsync),
                          icon: Icons.download,
                          label: 'Catálogo',
                          isMobile: isMobile,
                        ),
                        _buildHeaderButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CatalogEditorPage())),
                          icon: Icons.palette_outlined,
                          label: 'Design',
                          isMobile: isMobile,
                        ),
                        _buildHeaderButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddPlanPage())),
                          icon: Icons.add,
                          label: 'Novo Plano',
                          isMobile: isMobile,
                          isPrimary: true,
                        ),
                      ],
                    ),
                  ],
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Planos e Pacotes',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Row(
                      children: [
                        _buildHeaderButton(
                          onPressed: () => _handlePrintFullCatalog(context, ref, plansAsync),
                          icon: Icons.download,
                          label: 'Catálogo Completo',
                          isMobile: false,
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CatalogEditorPage())),
                          icon: const Icon(Icons.palette_outlined),
                          tooltip: 'Configurar Identidade do Catálogo',
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddPlanPage())),
                          icon: const Icon(Icons.add),
                          label: const Text('Novo Plano'),
                        ),
                      ],
                    ),
                  ],
                ),
          const SizedBox(height: 24),
          Expanded(
            child: plansAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Erro: $err')),
              data: (plans) {
                if (plans.isEmpty) {
                  return const Center(child: Text('Nenhum plano cadastrado.'));
                }
                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 400,
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: plans.length,
                  itemBuilder: (context, index) {
                    final plan = plans[index];
                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                             Row(
                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                               children: [
                                 Expanded(
                                   child: Text(
                                     plan.name, 
                                     style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                     overflow: TextOverflow.ellipsis,
                                   ),
                                 ),
                                 PopupMenuButton(
                                   itemBuilder: (context) => [
                                     PopupMenuItem(
                                       child: const Text('Editar'),
                                       onTap: () {
                                         Future.delayed(
                                           Duration.zero, 
                                           () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddPlanPage(planToEdit: plan)))
                                         );
                                       },
                                     ),
                                     PopupMenuItem(
                                       child: const Text('Excluir', style: TextStyle(color: Colors.red)),
                                       onTap: () {
                                         // Confirm dialog if needed, for now direct delete
                                         ref.read(planControllerProvider.notifier).deletePlan(plan.id);
                                       },
                                     ),
                                   ],
                                 )
                               ],
                             ),
                             const Divider(),
                             Expanded(
                               child: Text(
                                 plan.description,
                                 style: const TextStyle(color: Colors.grey), 
                                 maxLines: 4, 
                                 overflow: TextOverflow.ellipsis
                               ),
                             ),
                             const SizedBox(height: 8),
                             Row(
                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                               children: [
                                 IconButton(
                                   icon: const Icon(Icons.print_outlined),
                                   onPressed: () async {
                                     try {
                                       final products = await ref.read(productsStreamProvider.future);
                                       if (context.mounted) {
                                         showDialog(
                                            context: context,
                                            barrierDismissible: false,
                                            builder: (_) => const Center(child: CircularProgressIndicator()),
                                         );
                                         await PlanPrinter.printPlan(plan, products);
                                         if (context.mounted) Navigator.pop(context);
                                       }
                                     } catch (e) {
                                       if (context.mounted) {
                                         Navigator.of(context).popUntil((route) => route.isFirst || route is! DialogRoute);
                                         ScaffoldMessenger.of(context).showSnackBar(
                                           SnackBar(content: Text('Erro ao imprimir plano: $e')),
                                         );
                                       }
                                     }
                                   },
                                   tooltip: 'Imprimir Catálogo do Plano',
                                 ),
                                 Text(
                                   currencyFormat.format(plan.value),
                                   style: TextStyle(
                                     fontSize: 20, 
                                     fontWeight: FontWeight.bold,
                                     color: AppColors.primary,
                                   ),
                                 ),
                               ],
                             )
                          ],
                        ),
                      ),
                    );
                  },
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

  Widget _buildHeaderButton({
    required VoidCallback onPressed,
    required IconData icon,
    required String label,
    required bool isMobile,
    bool isPrimary = false,
  }) {
    if (isPrimary) {
      return ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: isMobile ? 18 : 20),
        label: Text(label, style: TextStyle(fontSize: isMobile ? 12 : 14)),
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: isMobile ? 18 : 20),
      label: Text(label, style: TextStyle(fontSize: isMobile ? 12 : 14)),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
      ),
    );
  }

  Future<void> _handlePrintFullCatalog(BuildContext context, WidgetRef ref, AsyncValue<List<PlanEntity>> plansAsync) async {
    try {
      final plans = plansAsync.value ?? [];
      final products = await ref.read(productsStreamProvider.future);
      
      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator()),
        );
        
        final doc = await FirebaseFirestore.instance.collection('config').doc('catalog_branding').get();
        CatalogBranding branding = doc.exists ? CatalogBranding.fromJson(doc.data()!) : const CatalogBranding();
        
        await CatalogPrinter.printFullCatalog(plans, products, branding: branding);
        
        if (context.mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst || route is! DialogRoute);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao gerar catálogo: $e')),
        );
      }
    }
  }
}
