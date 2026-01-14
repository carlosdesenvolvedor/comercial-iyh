
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../../features/products/presentation/pages/product_list_page.dart';
import '../../../features/clients/presentation/pages/client_list_page.dart';
import '../../../features/quotes/presentation/pages/quote_list_page.dart';
import '../../../features/orders/presentation/pages/order_list_page.dart';
import '../../../features/suppliers/presentation/pages/supplier_list_page.dart';
import '../../../features/contracts/presentation/pages/contract_list_page.dart';
import '../../../features/purchases/presentation/pages/ai_purchases_page.dart';
import '../../../features/plans/presentation/pages/plan_list_page.dart';
import '../../../features/products/presentation/pages/market_browser_page.dart';

class AppShell extends StatefulWidget {
  final Widget child;
  final String title;

  const AppShell({super.key, required this.child, required this.title});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  bool _isCollapsed = false;

  final List<Map<String, dynamic>> _menuItems = [
    {'icon': Icons.dashboard_rounded, 'label': 'Dashboard', 'route': '/'},
    {'icon': Icons.inventory_2_rounded, 'label': 'Produtos', 'route': '/products'},
    {'icon': Icons.local_shipping_rounded, 'label': 'Fornecedores', 'route': '/suppliers'},
    {'icon': Icons.people_rounded, 'label': 'Clientes', 'route': '/clients'},
    {'icon': Icons.request_quote_rounded, 'label': 'Orçamentos', 'route': '/quotes'},
    {'icon': Icons.shopping_cart_rounded, 'label': 'Pedidos', 'route': '/orders'},
    {'icon': Icons.assignment_rounded, 'label': 'Contratos', 'route': '/contracts'},
    {'icon': Icons.card_membership_rounded, 'label': 'Planos', 'route': '/plans'},
    {'icon': Icons.analytics_rounded, 'label': 'IA & Compras', 'route': '/purchases'},
    {'icon': Icons.search_rounded, 'label': 'Pesquisa Mercado', 'route': '/research'},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sideBarColor = isDark ? AppColors.surfaceDark : Colors.white;
    final isMobile = MediaQuery.of(context).size.width < 900;

    // Map index to Widget
    final pages = [
      const DashboardPage(),
      const ProductListPage(),
      const SupplierListPage(),
      const ClientListPage(),
      const QuoteListPage(),
      const OrderListPage(),
      const ContractListPage(),
      const PlanListPage(),
      const AiPurchasesPage(),
      const MarketBrowserPage(),
    ];

    Widget buildSidebar({bool isDrawer = false}) {
      return Container(
        width: _isCollapsed && !isDrawer ? 80 : 250,
        decoration: BoxDecoration(
          color: sideBarColor,
          border: Border(
            right: BorderSide(
              color: isDark ? Colors.white10 : Colors.grey.shade200,
            ),
          ),
        ),
        child: Column(
          children: [
            // Logo Area
            Container(
              height: 70,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: (_isCollapsed && !isDrawer)
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/images/logo_desch1.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  if (!(_isCollapsed && !isDrawer)) ...[
                    const SizedBox(width: 12),
                    const Text(
                      'IYH', // Updated name
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            const Divider(height: 1),
            
            // Navigation
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
                itemCount: _menuItems.length,
                separatorBuilder: (_, __) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final item = _menuItems[index];
                  final isSelected = _selectedIndex == index;

                  return InkWell(
                    onTap: () {
                      setState(() => _selectedIndex = index);
                      if (isDrawer) Navigator.pop(context);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withOpacity(0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: (_isCollapsed && !isDrawer)
                            ? MainAxisAlignment.center
                            : MainAxisAlignment.start,
                        children: [
                          Icon(
                            item['icon'],
                            color: isSelected
                                ? AppColors.primary
                                : (isDark ? Colors.grey : Colors.grey.shade600),
                            size: 24,
                          ),
                          if (!(_isCollapsed && !isDrawer)) ...[
                            const SizedBox(width: 12),
                            Text(
                              item['label'],
                              style: TextStyle(
                                color: isSelected
                                    ? AppColors.primary
                                    : (isDark ? Colors.white : Colors.grey.shade800),
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Collapse Button (Desktop Only)
             if (!isDrawer)
               Container(
                padding: const EdgeInsets.all(16),
                child: InkWell(
                  onTap: () => setState(() => _isCollapsed = !_isCollapsed),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                         _isCollapsed ? Icons.keyboard_arrow_right : Icons.keyboard_arrow_left,
                         color: Colors.grey,
                      ),
                      if (!_isCollapsed)
                        const Text(' Recolher', style: TextStyle(color: Colors.grey))
                    ],
                  ),
                ),
               ),
          ],
        ),
      );
    }

    return Scaffold(
      drawer: isMobile ? Drawer(child: buildSidebar(isDrawer: true)) : null,
      body: SafeArea(
        child: Row(
          children: [
          if (!isMobile) buildSidebar(),
          Expanded(
            child: Column(
              children: [
                // TopBar
                Container(
                  height: 70,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : Colors.white,
                    border: Border(
                      bottom: BorderSide(
                        color: isDark ? Colors.white10 : Colors.grey.shade200,
                      ),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      if (isMobile) ...[
                        Builder(
                          builder: (context) => IconButton(
                            icon: const Icon(Icons.menu),
                            onPressed: () => Scaffold.of(context).openDrawer(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            'assets/images/logo_desch1.png',
                            height: 32,
                            width: 32,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                      if (!isMobile) ...[
                        Text(
                          widget.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const Spacer(),
                      ],
                      if (isMobile) const Spacer(),
                      
                      // Search Bar (Hidden on small mobile if needed, or smaller)
                      if (!isMobile || MediaQuery.of(context).size.width > 500)
                        Container(
                          width: isMobile ? 200 : 300,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.backgroundDark : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              const Icon(Icons.search, size: 20, color: Colors.grey),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: TextField(
                                  decoration: InputDecoration(
                                    hintText: 'Buscar...',
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  style: TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(width: 16),
                      
                      // Icons
                      IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
                      if (!isMobile)
                        IconButton(onPressed: () {}, icon: const Icon(Icons.settings_outlined)),
                      const SizedBox(width: 16),
                      const CircleAvatar(
                        backgroundColor: AppColors.primary,
                        child: Text('AD', style: TextStyle(color: Colors.white, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
                Expanded(child: pages[_selectedIndex]),
              ],
            ),
          ),
        ],
      ),
     ),
    );
  }
}
