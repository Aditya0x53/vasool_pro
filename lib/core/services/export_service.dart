import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' as pdf;
import 'package:pdf/widgets.dart' as pw;
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/utils/formatters.dart';

enum ExportFormat { excel, csv, pdf }

/// Tabular report definition for export.
class ExportReport {
  const ExportReport({
    required this.title,
    required this.headers,
    required this.rows,
    this.subtitle,
    this.summaryLines = const [],
    this.generatedAt,
  });

  final String title;
  final String? subtitle;
  final List<String> summaryLines;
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

/// Exports reports to PDF, Excel, and CSV formats with Tamil & Rupee support.
class ExportService {
  ExportService();

  static const _brandColor = pdf.PdfColor.fromInt(0xFF1E3A8A);
  static const _summaryBg = pdf.PdfColor.fromInt(0xFFF1F5F9);
  static pw.Font? _cachedBaseFont;
  static pw.Font? _cachedTamilFont;

  Future<pw.ThemeData?> _loadPdfTheme() async {
    try {
      _cachedBaseFont ??=
          pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans.ttf'));
      _cachedTamilFont ??=
          pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSansTamil.ttf'));

      return pw.ThemeData.withFont(
        base: _cachedBaseFont!,
        bold: _cachedBaseFont!,
        fontFallback: [_cachedTamilFont!],
      );
    } catch (_) {
      return null;
    }
  }

  Future<ExportResult> export({
    required ExportReport report,
    required ExportFormat format,
    String? fileName,
  }) async {
    switch (format) {
      case ExportFormat.excel:
        return _exportExcel(report, fileName);
      case ExportFormat.csv:
        return _exportCsv(report, fileName);
      case ExportFormat.pdf:
        return _exportPdf(report, fileName);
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
    final theme = await _loadPdfTheme();
    final doc = pw.Document(theme: theme);

    doc.addPage(
      pw.MultiPage(
        pageFormat: pdf.PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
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
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  DateFormatter.displayWithTime(generatedAt),
                  style: const pw.TextStyle(fontSize: 8),
                ),
              ],
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              report.title,
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            if (report.subtitle != null) ...[
              pw.SizedBox(height: 3),
              pw.Text(report.subtitle!, style: const pw.TextStyle(fontSize: 9)),
            ],
            pw.SizedBox(height: 8),
            pw.Divider(color: _brandColor, thickness: 1),
            pw.SizedBox(height: 6),
          ],
        ),
        build: (context) => [
          if (report.summaryLines.isNotEmpty) ...[
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: _summaryBg,
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Wrap(
                spacing: 16,
                runSpacing: 4,
                children: report.summaryLines
                    .map(
                      (line) => pw.Text(
                        line,
                        style: pw.TextStyle(
                          fontSize: 8.5,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            pw.SizedBox(height: 10),
          ],
          if (report.rows.isEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 20),
              child: pw.Text(
                'No payment records found for the selected filter.',
                style: const pw.TextStyle(fontSize: 10),
              ),
            )
          else
            pw.TableHelper.fromTextArray(
              headers: report.headers,
              data: report.rows,
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: pdf.PdfColors.white,
                fontSize: 7.5,
              ),
              headerDecoration: const pw.BoxDecoration(color: _brandColor),
              cellStyle: const pw.TextStyle(fontSize: 7.2),
              cellPadding:
                  const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              cellAlignment: pw.Alignment.centerLeft,
              border: pw.TableBorder.all(
                color: pdf.PdfColors.grey300,
                width: 0.5,
              ),
            ),
          pw.SizedBox(height: 10),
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
    if (report.summaryLines.isNotEmpty) {
      sheet.appendRow(report.summaryLines.map(TextCellValue.new).toList());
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
      if (report.summaryLines.isNotEmpty) report.summaryLines,
      [
        'Generated: ${DateFormatter.displayWithTime(report.generatedAt ?? DateTime.now())}',
      ],
      [],
      report.headers,
      ...report.rows,
    ];

    final csv = const ListToCsvConverter().convert(rows);
    final bom = <int>[0xEF, 0xBB, 0xBF];
    final bytes = Uint8List.fromList([...bom, ...utf8.encode(csv)]);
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
    final safeSlug = slug.isEmpty ? 'vasool_report' : slug;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${safeSlug}_$timestamp.$extension';
  }
}

final exportServiceProvider = Provider<ExportService>((ref) {
  return ExportService();
});
