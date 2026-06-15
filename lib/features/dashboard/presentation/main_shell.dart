import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/router/app_router.dart';
import 'package:vasool_pro/features/collection/presentation/collection_screen.dart';
import 'package:vasool_pro/features/customers/presentation/customers_screen.dart';
import 'package:vasool_pro/features/dashboard/presentation/dashboard_screen.dart';
import 'package:vasool_pro/features/expense/presentation/expense_screen.dart';
import 'package:vasool_pro/features/reports/presentation/reports_screen.dart';
import 'package:vasool_pro/features/settings/presentation/settings_screen.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  static const _screens = [
    CollectionScreen(),
    ExpenseScreen(),
    CustomersScreen(),
    ReportsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(shellTabIndexProvider);
    final l10n = context.l10n;

    return Scaffold(
      body: IndexedStack(
        index: index,
        children: _screens,
      ),
      floatingActionButton: index == 0
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/quick-pay'),
              icon: const Icon(Icons.flash_on),
              label: Text(l10n.quickPay),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          ref.read(shellTabIndexProvider.notifier).state = i;
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.payments_outlined),
            selectedIcon: const Icon(Icons.payments),
            label: l10n.navCollection,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: l10n.navExpense,
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outline),
            selectedIcon: const Icon(Icons.people),
            label: l10n.navCustomers,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: const Icon(Icons.bar_chart),
            label: l10n.navReports,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.navSettings,
          ),
        ],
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
