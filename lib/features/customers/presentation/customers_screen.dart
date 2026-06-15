import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';

final customersListProvider = FutureProvider.autoDispose((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user != null && !user.isAdmin) {
    return ref.read(customerRepositoryProvider).filterByCollector(user.id);
  }
  return ref.read(customerRepositoryProvider).getAll();
});

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final customersAsync = ref.watch(customersListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.customers),
        actions: [
          IconButton(
            onPressed: () => context.push('/areas'),
            icon: const Icon(Icons.map_outlined),
          ),
          if (ref.watch(currentUserProvider)?.isAdmin ?? false)
            IconButton(
              onPressed: () => context.push('/customers/new'),
              icon: const Icon(Icons.person_add),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.search,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: customersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (customers) {
                final filtered = _query.isEmpty
                    ? customers
                    : customers
                        .where(
                          (c) =>
                              c.name.contains(_query) ||
                              c.phone.contains(_query),
                        )
                        .toList();
                if (filtered.isEmpty) {
                  return Center(child: Text(l10n.noData));
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(customersListProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final c = filtered[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.15),
                            backgroundImage: c.photoPath != null
                                ? NetworkImage(c.photoPath!)
                                : null,
                            child: c.photoPath == null
                                ? Text(c.name.characters.first)
                                : null,
                          ),
                          title: Text(
                            c.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text('${c.phone}\n${c.address ?? ''}'),
                          isThreeLine: true,
                          trailing: PopupMenuButton(
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'call',
                                child: Text(l10n.callCustomer),
                              ),
                              PopupMenuItem(
                                value: 'whatsapp',
                                child: Text(l10n.whatsappCustomer),
                              ),
                              PopupMenuItem(
                                value: 'loan',
                                child: Text(l10n.newLoan),
                              ),
                            ],
                            onSelected: (v) async {
                              if (v == 'call') {
                                await launchUrl(Uri.parse('tel:${c.phone}'));
                              } else if (v == 'whatsapp') {
                                await launchUrl(
                                  Uri.parse('https://wa.me/91${c.phone}'),
                                );
                              } else if (v == 'loan') {
                                context.push('/loans/new?customerId=${c.id}');
                              }
                            },
                          ),
                          onTap: () => context.push('/customers/${c.id}'),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/customers/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
