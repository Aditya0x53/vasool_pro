import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/utils/formatters.dart';

enum ExportFormat { pdf, excel, csv }

/// Tabular report definition for export.
class ExportReport {
  const ExportReport({
    required this.title,
    required this.headers,
    required this.rows,
    this.subtitle,
    this.generatedAt,
  });

  final String title;
  final String? subtitle;
  final List<String> headers;
  final List<List<String>> rows;
  final DateTime? generatedAt;
}

/// Export result with file path and bytes.
class ExportResult {
  const ExportResult({
    required this.filePath,
    required this.bytes,
    required this.format,
  });

  final String filePath;
  final Uint8List bytes;
  final ExportFormat format;
}

/// Exports reports to PDF, Excel, and CSV formats.
class ExportService {
  ExportService();

  static const _brandColor = PdfColor.fromInt(0xFFFF5A36);

  Future<ExportResult> export({
    required ExportReport report,
    required ExportFormat format,
    String? fileName,
  }) async {
    switch (format) {
      case ExportFormat.pdf:
        return _exportPdf(report, fileName);
      case ExportFormat.excel:
        return _exportExcel(report, fileName);
      case ExportFormat.csv:
        return _exportCsv(report, fileName);
    }
  }

  Future<ExportResult> exportPdf(ExportReport report, {String? fileName}) =>
      _exportPdf(report, fileName);

  Future<ExportResult> exportExcel(ExportReport report, {String? fileName}) =>
      _exportExcel(report, fileName);

  Future<ExportResult> exportCsv(ExportReport report, {String? fileName}) =>
      _exportCsv(report, fileName);

  Future<ExportResult> _exportPdf(ExportReport report, String? fileName) async {
    final generatedAt = report.generatedAt ?? DateTime.now();
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  AppConstants.appName,
                  style: pw.TextStyle(
                    color: _brandColor,
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  DateFormatter.display(generatedAt),
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              report.title,
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            if (report.subtitle != null) ...[
              pw.SizedBox(height: 4),
              pw.Text(report.subtitle!, style: const pw.TextStyle(fontSize: 10)),
            ],
            pw.SizedBox(height: 12),
            pw.Divider(color: _brandColor),
          ],
        ),
        build: (context) => [
          pw.TableHelper.fromTextArray(
            headers: report.headers,
            data: report.rows,
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
              fontSize: 9,
            ),
            headerDecoration: const pw.BoxDecoration(color: _brandColor),
            cellStyle: const pw.TextStyle(fontSize: 8),
            cellAlignment: pw.Alignment.centerLeft,
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          ),
          pw.SizedBox(height: 12),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              'Total rows: ${report.rows.length}',
              style: const pw.TextStyle(fontSize: 8),
            ),
          ),
        ],
      ),
    );

    final bytes = Uint8List.fromList(await doc.save());
    final path = await _writeFile(
      fileName ?? _defaultFileName(report.title, 'pdf'),
      bytes,
    );
    return ExportResult(filePath: path, bytes: bytes, format: ExportFormat.pdf);
  }

  Future<ExportResult> _exportExcel(
    ExportReport report,
    String? fileName,
  ) async {
    final excel = Excel.createExcel();
    final sheetName = excel.getDefaultSheet() ?? 'Report';
    final sheet = excel[sheetName];

    sheet.appendRow([TextCellValue(report.title)]);
    if (report.subtitle != null) {
      sheet.appendRow([TextCellValue(report.subtitle!)]);
    }
    sheet.appendRow([
      TextCellValue(
        'Generated: ${DateFormatter.displayWithTime(report.generatedAt ?? DateTime.now())}',
      ),
    ]);
    sheet.appendRow([]);

    sheet.appendRow(report.headers.map(TextCellValue.new).toList());
    for (final row in report.rows) {
      sheet.appendRow(row.map(TextCellValue.new).toList());
    }

    final bytes = Uint8List.fromList(excel.encode()!);
    final path = await _writeFile(
      fileName ?? _defaultFileName(report.title, 'xlsx'),
      bytes,
    );
    return ExportResult(
      filePath: path,
      bytes: bytes,
      format: ExportFormat.excel,
    );
  }

  Future<ExportResult> _exportCsv(ExportReport report, String? fileName) async {
    final rows = <List<String>>[
      [report.title],
      if (report.subtitle != null) [report.subtitle!],
      [
        'Generated: ${DateFormatter.displayWithTime(report.generatedAt ?? DateTime.now())}',
      ],
      [],
      report.headers,
      ...report.rows,
    ];

    final csv = const ListToCsvConverter().convert(rows);
    final bytes = Uint8List.fromList(utf8.encode(csv));
    final path = await _writeFile(
      fileName ?? _defaultFileName(report.title, 'csv'),
      bytes,
    );
    return ExportResult(
      filePath: path,
      bytes: bytes,
      format: ExportFormat.csv,
    );
  }

  Future<String> _writeFile(String fileName, Uint8List bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final exportsDir = Directory(p.join(dir.path, 'exports'));
    if (!await exportsDir.exists()) {
      await exportsDir.create(recursive: true);
    }
    final file = File(p.join(exportsDir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  String _defaultFileName(String title, String extension) {
    final slug = title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${slug}_$timestamp.$extension';
  }
}

final exportServiceProvider = Provider<ExportService>((ref) {
  return ExportService();
});
