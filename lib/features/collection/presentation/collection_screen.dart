import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/data/models/collection_model.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';
import 'package:vasool_pro/features/dashboard/presentation/dashboard_screen.dart';

final collectionsProvider = FutureProvider.autoDispose((ref) async {
  return ref.read(collectionRepositoryProvider).getAll();
});

class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final collectionsAsync = ref.watch(collectionsProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: showAppBar
          ? AppBar(
              title: Text(l10n.todayCollectionTitle),
              actions: [
                IconButton(
                  onPressed: () => context.push('/search'),
                  icon: const Icon(Icons.search),
                ),
              ],
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(collectionsProvider),
        child: CustomScrollView(
          slivers: [
            if (showAppBar)
              const SliverToBoxAdapter(
                child: DashboardScreen(compact: true),
              ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: collectionsAsync.when(
                loading: () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => SliverFillRemaining(
                  child: Center(child: Text('$e')),
                ),
                data: (collections) {
                  if (collections.isEmpty) {
                    return SliverFillRemaining(
                      child: Center(child: Text(l10n.noData)),
                    );
                  }
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final c = collections[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.15),
                              child: const Icon(
                                Icons.payments,
                                color: AppColors.primary,
                              ),
                            ),
                            title: Text(
                              CurrencyFormatter.format(c.amount),
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              '${DateFormatter.display(c.collectionDate)} • ${c.receiptNumber}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.receipt_long),
                              onPressed: () =>
                                  context.push('/receipt/${c.id}'),
                            ),
                            onTap: () => context.push('/receipt/${c.id}'),
                          ),
                        );
                      },
                      childCount: collections.length,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: null,
    );
  }
}
