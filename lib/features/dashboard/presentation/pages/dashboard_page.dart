
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:sistema_iyh/core/services/ai_service.dart';
import 'package:sistema_iyh/core/theme/app_colors.dart';
import 'package:sistema_iyh/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:sistema_iyh/features/orders/domain/entities/order_entity.dart';
import 'package:sistema_iyh/features/orders/presentation/pages/order_detail_page.dart';
import 'package:sistema_iyh/features/contracts/presentation/providers/contract_providers.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;
    
    final dashboardAsync = ref.watch(dashboardDataProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: dashboardAsync.when(
        data: (stats) {
          final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats Area
              if (isMobile)
                Column(
                  children: [
                    Row(
                      children: [
                        _StatCard(
                          title: 'Total Orçamentos',
                          value: currencyFormat.format(stats.totalQuotesValue),
                          change: '${stats.pendingQuotesCount} Pendentes', 
                          isPositive: true,
                          icon: Icons.attach_money_rounded,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 16),
                        _StatCard(
                          title: 'Pedidos Ativos',
                          value: stats.activeOrdersCount.toString(),
                          change: 'Em andamento',
                          isPositive: true,
                          icon: Icons.shopping_bag_outlined,
                          color: Colors.purple,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _StatCard(
                          title: 'Total Clientes',
                          value: stats.newClientsCount.toString(),
                          change: 'Cadastrados',
                          isPositive: true,
                          icon: Icons.people_outline,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 16),
                        _StatCard(
                          title: 'Faturamento Pedidos',
                          value: currencyFormat.format(stats.totalOrdersValue),
                          change: 'Total Geral',
                          isPositive: true,
                          icon: Icons.monetization_on_outlined,
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    _StatCard(
                      title: 'Total Orçamentos',
                      value: currencyFormat.format(stats.totalQuotesValue),
                      change: '${stats.pendingQuotesCount} Pendentes',
                      isPositive: true,
                      icon: Icons.attach_money_rounded,
                      color: Colors.blue,
                    ),
                    const SizedBox(width: 16),
                    _StatCard(
                      title: 'Pedidos Ativos',
                      value: stats.activeOrdersCount.toString(),
                      change: 'Em andamento',
                      isPositive: true,
                      icon: Icons.shopping_bag_outlined,
                      color: Colors.purple,
                    ),
                    const SizedBox(width: 16),
                    _StatCard(
                      title: 'Total Clientes',
                      value: stats.newClientsCount.toString(),
                      change: 'Cadastrados',
                      isPositive: true,
                      icon: Icons.people_outline,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 16),
                    _StatCard(
                      title: 'Faturamento Pedidos',
                      value: currencyFormat.format(stats.totalOrdersValue),
                      change: 'Total Geral',
                      isPositive: true,
                      icon: Icons.monetization_on_outlined,
                      color: Colors.green,
                    ),
                  ],
                ),


              const SizedBox(height: 24),
              
              // AI Business Intelligence Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     isMobile 
                       ? Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             const Row(
                               children: [
                                 Icon(Icons.auto_awesome, color: Colors.white),
                                 SizedBox(width: 12),
                                 Text(
                                   'IA de Negócios',
                                   style: TextStyle(
                                     color: Colors.white,
                                     fontSize: 18,
                                     fontWeight: FontWeight.bold,
                                   ),
                                 ),
                               ],
                             ),
                             const SizedBox(height: 16),
                             ElevatedButton.icon(
                               onPressed: () => _showAiQuestionDialog(context, ref),
                               icon: const Icon(Icons.chat_bubble_outline),
                               label: const Text('Fazer Pergunta'),
                               style: ElevatedButton.styleFrom(
                                 backgroundColor: Colors.white,
                                 foregroundColor: AppColors.primary,
                                 minimumSize: const Size(double.infinity, 45),
                               ),
                             ),
                           ],
                         )
                       : Row(
                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                           children: [
                             const Row(
                               children: [
                                 Icon(Icons.auto_awesome, color: Colors.white),
                                 SizedBox(width: 12),
                                 Text(
                                   'IA de Negócios',
                                   style: TextStyle(
                                     color: Colors.white,
                                     fontSize: 20,
                                     fontWeight: FontWeight.bold,
                                   ),
                                 ),
                               ],
                             ),
                              ElevatedButton.icon(
                                 onPressed: () => _showAiQuestionDialog(context, ref),
                                 icon: const Icon(Icons.chat_bubble_outline),
                                 label: const Text('Fazer Pergunta'),
                                 style: ElevatedButton.styleFrom(
                                   backgroundColor: Colors.white,
                                   foregroundColor: AppColors.primary,
                                ),
                             ),
                           ],
                         ),
                     const SizedBox(height: 12),
                     const Text(
                       'Obtenha insights profundos sobre seu negócio. Pergunte coisas como "Qual produto vendeu mais este mês?" ou "Previsão de faturamento para próxima semana".',
                       style: TextStyle(color: Colors.white70),
                     ),
                   ],
                ),
              ),

              const SizedBox(height: 24),

              // Main Content Area
              if (isMobile)
                 Column(
                  children: [
                    _buildChartSection(context, stats),
                    const SizedBox(height: 24),
                    _buildRecentOrdersSection(context, stats.recentOrders),
                  ],
                 )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: _buildChartSection(context, stats)),
                    const SizedBox(width: 24),
                    Expanded(child: _buildRecentOrdersSection(context, stats.recentOrders)),
                  ],
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Erro ao carregar dashboard: $e')),
      ),
    );
  }

  Widget _buildChartSection(BuildContext context, DashboardStats stats) {
    return _ChartSection(stats: stats);
  }

  Widget _buildRecentOrdersSection(BuildContext context, List<OrderEntity> orders) {
    return _RecentOrdersSection(orders: orders);
  }

  void _showAiQuestionDialog(BuildContext context, WidgetRef ref) {
    final textController = TextEditingController();
    String? _response;
    bool _isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Row(children: [Icon(Icons.auto_awesome, color: AppColors.primary), SizedBox(width: 8), Text('IA - Insights')]),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_response == null)
                  TextField(
                     controller: textController,
                     decoration: const InputDecoration(
                       hintText: 'Digite sua pergunta (ex: Qual previsão de vendas?)...',
                       border: OutlineInputBorder(),
                     ),
                     maxLines: 3,
                     enabled: !_isLoading,
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SingleChildScrollView(
                      child: Text(_response!, style: const TextStyle(fontSize: 14)),
                    ),
                  ),
                const SizedBox(height: 16),
                if (_isLoading)
                   const Center(child: CircularProgressIndicator())
                else if (_response == null)
                   const Text('Conectado ao backend local (Porta 9600).', style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                   if (_response != null) {
                     // Reset to ask another
                     setState(() {
                       _response = null;
                       textController.clear();
                     });
                   } else {
                     Navigator.pop(ctx);
                   }
                }, 
                child: Text(_response != null ? 'Outra Pergunta' : 'Cancelar')
              ),
              if (_response == null)
                ElevatedButton(
                  onPressed: _isLoading ? null : () async {
                    if (textController.text.isEmpty) return;
                    
                    setState(() => _isLoading = true);
                    
                    try {
                       final stats = ref.read(dashboardDataProvider).value;
                       final contracts = ref.read(contractsStreamProvider).value;
                       Map<String, dynamic> contextData = {};
                       
                       if (stats != null) {
                          contextData = {
                            'ResumoFinanceiro': {
                              'totalFaturamentoPedidos': stats.totalOrdersValue,
                              'totalOrcamentosPendentes': stats.pendingQuotesCount,
                              'totalOrcamentosValor': stats.totalQuotesValue,
                            },
                            'VendasSemanais': stats.weeklySales,
                            'UltimosPedidos': stats.recentOrders.map((o) => {
                               'cliente': o.clientName,
                               'valor': o.totalValue,
                               'status': o.status,
                            }).toList(),
                          };
                       }
                       
                       if (contracts != null) {
                          contextData['ContratosExistentes'] = contracts.map((c) => {
                             'titulo': c.title,
                             'cliente': c.clientName,
                             'valor': c.value,
                             'status': c.status,
                          }).toList();
                       }

                       final answer = await ref.read(aiServiceProvider).askAssistant(
                         textController.text,
                         contextData: contextData,
                       );
                       
                       if (context.mounted) {
                         setState(() {
                           _isLoading = false;
                           _response = answer;
                         });
                       }
                    } catch (e) {
                       if (context.mounted) {
                         setState(() {
                           _isLoading = false;
                           _response = 'Erro: $e';
                         });
                       }
                    }
                  }, 
                  child: const Text('Perguntar')
                ),
               if (_response != null)
                 TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
            ],
          );
        }
      ),
    );
  }
}

class _ChartSection extends StatefulWidget {
  final DashboardStats stats;
  const _ChartSection({Key? key, required this.stats}) : super(key: key);

  @override
  State<_ChartSection> createState() => _ChartSectionState();
}

class _ChartSectionState extends State<_ChartSection> {
  String chartType = 'Barra';

  @override
  Widget build(BuildContext context) {
    double maxY = 100;
    if (widget.stats.weeklySales.isNotEmpty) {
      final maxVal = widget.stats.weeklySales.values.reduce((a, b) => a > b ? a : b);
      if (maxVal > 0) maxY = maxVal * 1.2;
    }

    return Container(
      height: 400,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Vendas (Últimos 7 dias)',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: chartType,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 'Barra', child: Text('Barra')),
                  DropdownMenuItem(value: 'Linha', child: Text('Linha')),
                  DropdownMenuItem(value: 'Pizza', child: Text('Pizza')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => chartType = value);
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Builder(
              builder: (context) {
                if (chartType == 'Barra') {
                  return BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxY,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (group) => Colors.blueGrey,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              rod.toY.toStringAsFixed(2),
                              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              const style = TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              );
                              String text = _getWeekDayName(value.toInt());
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(text, style: style),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              if (value == 0) return const SizedBox.shrink();
                              return Text(NumberFormat.compact().format(value), style: const TextStyle(fontSize: 10));
                            }
                          ),
                        ),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      barGroups: widget.stats.weeklySales.entries.map((e) {
                        return BarChartGroupData(
                          x: e.key,
                          barRods: [
                            BarChartRodData(
                              toY: e.value,
                              color: AppColors.primary,
                              width: 16,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  );
                } else if (chartType == 'Linha') {
                  return LineChart(
                    LineChartData(
                      maxY: maxY,
                      minY: 0,
                      lineBarsData: [
                        LineChartBarData(
                          spots: widget.stats.weeklySales.entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
                          isCurved: true,
                          color: AppColors.primary,
                          barWidth: 4,
                          dotData: FlDotData(show: true),
                        ),
                      ],
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              const style = TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              );
                              String text = _getWeekDayName(value.toInt());
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(text, style: style),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              if (value == 0) return const SizedBox.shrink();
                              return Text(NumberFormat.compact().format(value), style: const TextStyle(fontSize: 10));
                            }
                          ),
                        ),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                    ),
                  );
                } else if (chartType == 'Pizza') {
                  final total = widget.stats.weeklySales.values.fold(0.0, (a, b) => a + b);
                  final sections = widget.stats.weeklySales.entries.map((e) {
                    final percent = total == 0 ? 0 : (e.value / total) * 100;
                    return PieChartSectionData(
                      value: e.value,
                      title: '${percent.toStringAsFixed(1)}%',
                      color: AppColors.primary,
                      radius: 80,
                      titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    );
                  }).toList();
                  return PieChart(
                    PieChartData(
                      sections: sections,
                      centerSpaceRadius: 40,
                      sectionsSpace: 2,
                    ),
                  );
                } else {
                  return const Center(child: Text('Tipo de gráfico não suportado'));
                }
              },
            ),
          ),
        ],
      ),
    );
  }
  
  String _getWeekDayName(int day) {
    switch (day) {
      case 1: return 'Seg';
      case 2: return 'Ter';
      case 3: return 'Qua';
      case 4: return 'Qui';
      case 5: return 'Sex';
      case 6: return 'Sáb';
      case 7: return 'Dom';
      default: return '';
    }
  }

}

class _RecentOrdersSection extends StatelessWidget {
  final List<OrderEntity> orders;

  const _RecentOrdersSection({
    Key? key,
    required this.orders,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Últimos Pedidos',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: orders.isEmpty 
              ? const Center(child: Text('Nenhum pedido recente'))
              : ListView.separated(
              itemCount: orders.length,
              separatorBuilder: (_,__) => const Divider(),
              itemBuilder: (context, index) {
                final order = orders[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  onTap: () {
                     Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailPage(order: order)));
                  },
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Text('P${index + 1}'),
                  ),
                  title: Text(order.clientName),
                  subtitle: Text(NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(order.totalValue)),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getStatusLabel(order.status),
                      style: TextStyle(
                        fontSize: 12,
                        color: _getStatusColor(order.status),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PENDING': return Colors.orange;
      case 'PROCESSING': return Colors.blue;
      case 'SHIPPED': return Colors.purple;
      case 'DELIVERED': return Colors.green;
      case 'CANCELED': return Colors.red;
      case 'ANALYSIS': return Colors.orange;
      case 'SHOPPING': return Colors.blue;
      case 'FINISHED': return Colors.teal;
      case 'DELIVERY_ROUTE': return Colors.purple;
      case 'DELIVERED_1': return Colors.green;
      default: return Colors.grey;
    }
  }
  
  String _getStatusLabel(String status) {
      switch (status) {
      case 'PENDING': return 'Pendente';
      case 'PROCESSING': return 'Prod';
      case 'SHIPPED': return 'Env';
      case 'DELIVERED': return 'Ent';
      case 'CANCELED': return 'Canc';
      case 'ANALYSIS': return 'Análise';
      case 'SHOPPING': return 'Compras';
      case 'FINISHED': return 'Final.';
      case 'DELIVERY_ROUTE': return 'Rota';
      case 'DELIVERED_1': return 'Ent. 1';
      default: return status;
    }
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String change;
  final bool isPositive;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.change,
    required this.isPositive,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                Container(
                   padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                   decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                   ),
                   child: Text(change, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
                )
              ],
            ),
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20, 
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
