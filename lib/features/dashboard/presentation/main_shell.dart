import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/router/app_router.dart';
import 'package:vasool_pro/features/collection/presentation/collection_screen.dart';
import 'package:vasool_pro/features/customers/presentation/customers_screen.dart';
import 'package:vasool_pro/features/dashboard/presentation/dashboard_screen.dart';
import 'package:vasool_pro/features/expense/presentation/expense_screen.dart';
import 'package:vasool_pro/features/reports/presentation/reports_screen.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  static const _screens = [
    CollectionScreen(),
    CustomersScreen(),
    ExpenseScreen(),
    ReportsScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(shellTabIndexProvider);
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: index.clamp(0, _screens.length - 1),
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          height: 68,
          elevation: 0,
          backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
          indicatorColor: AppColors.primary.withValues(alpha: 0.14),
          selectedIndex: index.clamp(0, _screens.length - 1),
          onDestinationSelected: (i) {
            ref.read(shellTabIndexProvider.notifier).state = i;
          },
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.flash_on_outlined),
              selectedIcon: const Icon(Icons.flash_on, color: AppColors.primary),
              label: l10n.navCollection,
            ),
            NavigationDestination(
              icon: const Icon(Icons.people_outline),
              selectedIcon: const Icon(Icons.people, color: AppColors.primary),
              label: l10n.navCustomers,
            ),
            NavigationDestination(
              icon: const Icon(Icons.receipt_long_outlined),
              selectedIcon: const Icon(Icons.receipt_long, color: AppColors.primary),
              label: l10n.navExpense,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bar_chart_outlined),
              selectedIcon: const Icon(Icons.bar_chart, color: AppColors.primary),
              label: l10n.navReports,
            ),
          ],
        ),
      ),
    );
  }
}

/// Dashboard shown at top of collection tab
class CollectionWithDashboard extends ConsumerWidget {
  const CollectionWithDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: DashboardScreen(compact: true)),
        SliverFillRemaining(child: CollectionScreen(showAppBar: false)),
      ],
    );
  }
}
