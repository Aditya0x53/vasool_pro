import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/utils/formatters.dart';
import 'package:vasool_pro/data/models/collection_model.dart';
import 'package:vasool_pro/data/models/customer_model.dart';
import 'package:vasool_pro/data/models/loan_model.dart';

/// Receipt payload for PDF generation.
class ReceiptData {
  const ReceiptData({
    required this.collection,
    required this.customer,
    this.loan,
    this.collectorName,
    this.businessName = AppConstants.appName,
    this.businessPhone,
    this.businessAddress,
  });

  final CollectionModel collection;
  final CustomerModel customer;
  final LoanModel? loan;
  final String? collectorName;
  final String businessName;
  final String? businessPhone;
  final String? businessAddress;
}

/// Generates branded PDF receipts with embedded QR codes.
class PdfService {
  PdfService();

  static const _brandColor = PdfColor.fromInt(0xFFFF5A36);
  static const _darkColor = PdfColor.fromInt(0xFF0F172A);
  static const _mutedColor = PdfColor.fromInt(0xFF64748B);

  Future<Uint8List> generateReceipt(ReceiptData data) async {
    final qrBytes = await _buildQrImage(_qrPayload(data));
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _buildHeader(data),
            pw.SizedBox(height: 20),
            _buildReceiptMeta(data),
            pw.SizedBox(height: 16),
            _buildAmountBanner(data),
            pw.SizedBox(height: 16),
            _buildDetailsTable(data),
            pw.Spacer(),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Expanded(child: _buildFooter(data)),
                pw.SizedBox(width: 16),
                pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: _mutedColor, width: 0.5),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Image(
                        pw.MemoryImage(qrBytes),
                        width: 80,
                        height: 80,
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Verify Receipt',
                        style: pw.TextStyle(fontSize: 7, color: _mutedColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return doc.save();
  }

  Future<void> printReceipt(ReceiptData data) async {
    final bytes = await generateReceipt(data);
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  Future<void> shareReceipt(ReceiptData data) async {
    final bytes = await generateReceipt(data);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'receipt_${data.collection.receiptNumber}.pdf',
    );
  }

  pw.Widget _buildHeader(ReceiptData data) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: _brandColor,
        borderRadius: pw.BorderRadius.circular(12),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                data.businessName,
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              if (data.businessPhone != null)
                pw.Text(
                  data.businessPhone!,
                  style: const pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 9,
                  ),
                ),
            ],
          ),
          pw.Container(
            padding:
                const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.circular(20),
            ),
            child: pw.Text(
              'RECEIPT',
              style: pw.TextStyle(
                color: _brandColor,
                fontWeight: pw.FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildReceiptMeta(ReceiptData data) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        _metaBlock('Receipt No.', data.collection.receiptNumber),
        _metaBlock(
          'Date',
          DateFormatter.displayWithTime(data.collection.collectionDate),
        ),
      ],
    );
  }

  pw.Widget _metaBlock(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: pw.TextStyle(fontSize: 8, color: _mutedColor)),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
            color: _darkColor,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildAmountBanner(ReceiptData data) {
    final total = data.collection.amount + data.collection.penalty;
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromInt(0xFFFFF7ED),
        borderRadius: pw.BorderRadius.circular(12),
        border: pw.Border.all(color: _brandColor, width: 1),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Amount Received',
            style: pw.TextStyle(fontSize: 12, color: _darkColor),
          ),
          pw.Text(
            CurrencyFormatter.formatDecimal(total),
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
              color: _brandColor,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildDetailsTable(ReceiptData data) {
    final rows = <List<String>>[
      ['Customer', data.customer.name],
      if (data.customer.phone.isNotEmpty) ['Phone', data.customer.phone],
      if (data.loan != null) ['Loan No.', data.loan!.loanNumber],
      ['Payment Type', data.collection.paymentType.value.toUpperCase()],
      ['Collection', CurrencyFormatter.formatDecimal(data.collection.amount)],
      if (data.collection.penalty > 0)
        ['Penalty', CurrencyFormatter.formatDecimal(data.collection.penalty)],
      if (data.collectorName != null) ['Collector', data.collectorName!],
      if (data.collection.notes?.isNotEmpty == true)
        ['Notes', data.collection.notes!],
    ];

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      columnWidths: {
        0: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(3),
      },
      children: rows
          .map(
            (row) => pw.TableRow(
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Text(
                    row[0],
                    style: pw.TextStyle(fontSize: 9, color: _mutedColor),
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Text(
                    row[1],
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      color: _darkColor,
                    ),
                  ),
                ),
              ],
            ),
          )
          .toList(),
    );
  }

  pw.Widget _buildFooter(ReceiptData data) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Divider(color: _mutedColor),
        pw.SizedBox(height: 8),
        pw.Text(
          'Thank you for your payment.',
          style: pw.TextStyle(fontSize: 9, color: _mutedColor),
        ),
        pw.Text(
          'Generated by ${AppConstants.appName}',
          style: pw.TextStyle(fontSize: 8, color: _mutedColor),
        ),
        if (data.businessAddress != null)
          pw.Text(
            data.businessAddress!,
            style: pw.TextStyle(fontSize: 8, color: _mutedColor),
          ),
      ],
    );
  }

  String _qrPayload(ReceiptData data) {
    return [
      'VASOOL_PRO',
      data.collection.receiptNumber,
      data.collection.id,
      data.collection.amount.toStringAsFixed(2),
      DateFormatter.iso(data.collection.collectionDate),
    ].join('|');
  }

  Future<Uint8List> _buildQrImage(String data) async {
    final validation = QrValidator.validate(
      data: data,
      version: QrVersions.auto,
      errorCorrectionLevel: QrErrorCorrectLevel.M,
    );

    if (validation.status != QrValidationStatus.valid) {
      throw StateError('Invalid QR payload: $data');
    }

    final painter = QrPainter.withQr(
      qr: validation.qrCode!,
      eyeStyle: const QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: Color(0xFF0F172A),
      ),
      dataModuleStyle: const QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: Color(0xFF0F172A),
      ),
      emptyColor: Colors.white,
    );

    final imageData = await painter.toImageData(200);
    if (imageData == null) {
      throw StateError('Failed to render QR code image.');
    }
    return imageData.buffer.asUint8List();
  }
}

final pdfServiceProvider = Provider<PdfService>((ref) => PdfService());
