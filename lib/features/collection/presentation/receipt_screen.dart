import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vasool_pro/app.dart';
import 'package:vasool_pro/core/providers/repository_providers.dart';
import 'package:vasool_pro/core/services/pdf_service.dart';
import 'package:vasool_pro/core/services/whatsapp_service.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/data/models/loan_model.dart';

class ReceiptScreen extends ConsumerWidget {
  const ReceiptScreen({super.key, required this.collectionId});

  final String collectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return FutureBuilder<ReceiptData?>(
      future: _loadReceiptData(ref),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.receipt)),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.receipt)),
            body: Center(child: Text(l10n.noData)),
          );
        }

        final data = snapshot.data!;
        final pdfService = ref.read(pdfServiceProvider);

        return Scaffold(
          appBar: AppBar(title: Text(l10n.receipt)),
          body: PdfPreview(
            build: (_) => pdfService.generateReceipt(data),
            allowPrinting: true,
            allowSharing: false,
            canChangeOrientation: false,
            canChangePageFormat: false,
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final bytes = await pdfService.generateReceipt(data);
                        await Printing.layoutPdf(onLayout: (_) async => bytes);
                      },
                      icon: const Icon(Icons.print),
                      label: Text(l10n.print),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        final bytes = await pdfService.generateReceipt(data);
                        final file = XFile.fromData(
                          bytes,
                          name: '${data.collection.receiptNumber}.pdf',
                          mimeType: 'application/pdf',
                        );
                        await Share.shareXFiles([file]);
                      },
                      icon: const Icon(Icons.download),
                      label: Text(l10n.download),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                      ),
                      onPressed: () {
                        ref.read(whatsAppServiceProvider).shareReceipt(
                              customer: data.customer,
                              collection: data.collection,
                              loan: data.loan,
                            );
                      },
                      icon: const Icon(Icons.chat),
                      label: Text(l10n.shareWhatsApp),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<ReceiptData?> _loadReceiptData(WidgetRef ref) async {
    final collection =
        await ref.read(collectionRepositoryProvider).getById(collectionId);
    if (collection == null) return null;

    final customer = await ref
        .read(customerRepositoryProvider)
        .getById(collection.customerId);
    if (customer == null) return null;

    LoanModel? loan;
    if (collection.loanId != null) {
      loan = await ref
          .read(loanRepositoryProvider)
          .getById(collection.loanId!);
    }

    String? collectorName;
    if (collection.collectorId != null) {
      final user = await ref.read(authRepositoryProvider).getUserById(
            collection.collectorId!,
          );
      collectorName = user?.name;
    }

    return ReceiptData(
      collection: collection,
      customer: customer,
      loan: loan,
      collectorName: collectorName,
    );
  }
}
