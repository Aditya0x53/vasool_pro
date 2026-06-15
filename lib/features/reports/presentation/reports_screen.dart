import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/services/export_service.dart';
import 'package:vasool_pro/features/dashboard/presentation/dashboard_screen.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reports = [
      l10n.todayReport,
      l10n.weekReport,
      l10n.monthReport,
      l10n.yearReport,
      l10n.collectionReport,
      l10n.outstandingReport,
      l10n.areaReport,
      l10n.collectorReport,
      l10n.financeReport,
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reports)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.filters, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(label: Text(l10n.fromDate), onPressed: () {}),
              ActionChip(label: Text(l10n.toDate), onPressed: () {}),
              ActionChip(label: Text(l10n.selectArea), onPressed: () {}),
            ],
          ),
          const SizedBox(height: 16),
          ...reports.map(
            (title) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(title),
                trailing: PopupMenuButton<String>(
                  onSelected: (format) => _export(context, ref, title, format),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'pdf', child: Text(l10n.exportPdf)),
                    PopupMenuItem(value: 'excel', child: Text(l10n.exportExcel)),
                    PopupMenuItem(value: 'csv', child: Text(l10n.exportCsv)),
                  ],
                  icon: const Icon(Icons.download),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _export(
    BuildContext context,
    WidgetRef ref,
    String title,
    String format,
  ) async {
    final stats = await ref.read(dashboardRepositoryProvider).getDashboardStats();
    final export = ref.read(exportServiceProvider);
    final report = ExportReport(
      title: title,
      headers: ['Metric', 'Value'],
      rows: [
        ['Customers', '${stats.totalCustomers}'],
        ['Active Loans', '${stats.activeLoans}'],
        ['Today Collection', '${stats.todayCollection}'],
        ['Outstanding', '${stats.outstandingAmount}'],
      ],
    );

    String? path;
    switch (format) {
      case 'pdf':
        path = (await export.exportPdf(report)).filePath;
      case 'excel':
        path = (await export.exportExcel(report)).filePath;
      case 'csv':
        path = (await export.exportCsv(report)).filePath;
    }

    if (context.mounted && path != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Exported: $path')),
      );
    }
  }
}
