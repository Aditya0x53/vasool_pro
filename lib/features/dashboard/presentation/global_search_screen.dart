import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';

class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  final _controller = TextEditingController();
  List<dynamic> _results = [];
  bool _searching = false;

  Future<void> _search(String query) async {
    if (query.length < 2) {
      setState(() => _results = []);
      return;
    }
    setState(() => _searching = true);
    final customers =
        await ref.read(customerRepositoryProvider).search(query);
    final areas = await ref.read(areaRepositoryProvider).search(query);
    setState(() {
      _results = [...customers, ...areas];
      _searching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.globalSearch)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: l10n.search,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: _search,
            ),
          ),
          if (_searching) const LinearProgressIndicator(),
          Expanded(
            child: ListView.builder(
              itemCount: _results.length,
              itemBuilder: (_, i) {
                final item = _results[i];
                final isCustomer = item.runtimeType.toString().contains('Customer');
                return ListTile(
                  leading: Icon(
                    isCustomer ? Icons.person : Icons.location_city,
                  ),
                  title: Text(item.name),
                  subtitle: Text(isCustomer ? item.phone : (item.description ?? '')),
                  onTap: () {
                    if (isCustomer) {
                      context.push('/customers/${item.id}');
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
