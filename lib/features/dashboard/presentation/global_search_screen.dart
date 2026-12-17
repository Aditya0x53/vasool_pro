import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/widgets/voice_search_field.dart';
import 'package:vasool_pro/data/models/customer_model.dart';

class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  final _controller = TextEditingController();
  List<dynamic> _results = [];
  bool _searching = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _results = [];
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    final customers =
        await ref.read(customerRepositoryProvider).search(trimmed);
    final areas = await ref.read(areaRepositoryProvider).search(trimmed);
    if (!mounted) return;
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
            child: VoiceSearchField(
              controller: _controller,
              autofocus: true,
              sessionKey: 'global_search',
              hintText: '${l10n.search} (${l10n.customerName} / ${l10n.phone})...',
              onChanged: _search,
            ),
          ),
          if (_searching) const LinearProgressIndicator(),
          Expanded(
            child: ListView.builder(
              itemCount: _results.length,
              itemBuilder: (_, i) {
                final item = _results[i];
                final isCustomer = item is CustomerModel;
                return ListTile(
                  leading: Icon(
                    isCustomer ? Icons.person : Icons.location_city,
                  ),
                  title: Text(item.name),
                  subtitle:
                      Text(isCustomer ? item.phone : (item.description ?? '')),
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
