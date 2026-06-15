import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/features/auth/providers/auth_provider.dart';
import 'package:vasool_pro/data/models/area_model.dart';
final areasProvider = FutureProvider.autoDispose((ref) async {
  return ref.read(areaRepositoryProvider).getAll();
});

class AreasScreen extends ConsumerWidget {
  const AreasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final areasAsync = ref.watch(areasProvider);
    final isAdmin = ref.watch(currentUserProvider)?.isAdmin ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.areaManagement)),
      body: areasAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (areas) {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: areas.length,
            itemBuilder: (_, i) {
              final area = areas[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    child: const Icon(Icons.location_city, color: AppColors.primary),
                  ),
                  title: Text(area.name),
                  subtitle: Text(area.description ?? ''),
                  trailing: isAdmin
                      ? PopupMenuButton(
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text(l10n.edit),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text(l10n.delete),
                            ),
                          ],
                          onSelected: (v) async {
                            if (v == 'delete') {
                              await ref
                                  .read(areaRepositoryProvider)
                                  .delete(area.id);
                              ref.invalidate(areasProvider);
                            } else if (v == 'edit') {
                              _showAreaDialog(context, ref, area: area);
                            }
                          },
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () => _showAreaDialog(context, ref),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Future<void> _showAreaDialog(
    BuildContext context,
    WidgetRef ref, {
    AreaModel? area,
  }) async {
    final l10n = context.l10n;
    final nameController = TextEditingController(text: area?.name ?? '');
    final descController = TextEditingController(text: area?.description ?? '');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(area == null ? l10n.newArea : l10n.edit),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: l10n.areaName),
            ),
            TextField(
              controller: descController,
              decoration: InputDecoration(labelText: l10n.description),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              final repo = ref.read(areaRepositoryProvider);
              if (area == null) {
                await repo.create(
                  name: nameController.text.trim(),
                  description: descController.text.trim(),
                );
              } else {
                await repo.update(
                  area.copyWith(
                    name: nameController.text.trim(),
                    description: descController.text.trim(),
                    updatedAt: DateTime.now(),
                  ),
                );
              }
              ref.invalidate(areasProvider);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
