import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:vasool_pro/core/services/export_service.dart';
import 'package:vasool_pro/core/services/report_data_service.dart';
import 'package:vasool_pro/core/services/voice_service.dart';
import 'package:vasool_pro/core/widgets/voice_search_field.dart';

class _FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _FakePathProviderPlatform(this.tempPath);
  final String tempPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => tempPath;
}

class _FakeVoiceController extends VoiceController {
  @override
  Future<void> toggleListening({
    required String sessionId,
    required ValueChanged<String> onResult,
  }) async {
    if (state.isListening && state.activeSessionId == sessionId) {
      state = state.copyWith(isListening: false, clearSession: true);
      return;
    }
    state = state.copyWith(
      isListening: true,
      activeSessionId: sessionId,
      recognizedText: 'Murugan',
      clearError: true,
    );
    onResult('Murugan');
  }

  @override
  Future<void> setLocaleMode(
    VoiceLocaleMode mode, {
    String? restartSessionId,
    ValueChanged<String>? onResult,
  }) async {
    state = state.copyWith(localeMode: mode);
  }

  @override
  Future<void> stop([String? sessionId]) async {
    if (!mounted) return;
    if (sessionId == null || state.activeSessionId == sessionId) {
      state = state.copyWith(isListening: false, clearSession: true);
    }
  }
}

void main() {
  group('VoiceSearchField & VoiceController Tests', () {
    testWidgets(
      'VoiceSearchField types spoken name, shows clear button, and toggles locale without overflow',
      (tester) async {
        final controller = TextEditingController();
        var latestQuery = '';

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              voiceControllerProvider
                  .overrideWith((ref) => _FakeVoiceController()),
            ],
            child: MaterialApp(
              home: MediaQuery(
                data: const MediaQueryData(
                  size: Size(320, 640),
                  textScaler: TextScaler.linear(1.25),
                ),
                child: Scaffold(
                  body: Padding(
                    padding: const EdgeInsets.all(12),
                    child: VoiceSearchField(
                      controller: controller,
                      sessionKey: 'test_search',
                      hintText: 'பெயர் / எண் தேடுங்கள்...',
                      onChanged: (v) => latestQuery = v,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
        expect(find.byIcon(Icons.clear), findsNothing);

        // Tap mic button to trigger fake voice recognition
        await tester.tap(find.byIcon(Icons.mic_none_rounded));
        await tester.pump();

        expect(controller.text, equals('Murugan'));
        expect(latestQuery, equals('Murugan'));
        expect(find.byIcon(Icons.mic), findsOneWidget);
        expect(find.byIcon(Icons.clear), findsOneWidget);
        expect(find.text('EN'), findsOneWidget);

        // Toggle voice language from EN to தமிழ்
        await tester.tap(find.text('EN'));
        await tester.pump();
        expect(find.text('தமிழ்'), findsOneWidget);

        // Tap clear button
        await tester.tap(find.byIcon(Icons.clear));
        await tester.pump();
        expect(controller.text, isEmpty);
        expect(latestQuery, isEmpty);

        // Verify zero layout exceptions
        expect(tester.takeException(), isNull);
        controller.dispose();
      },
    );
  });

  group('Detailed Reports & Unicode Export Tests', () {
    test('PaymentReportEntry calculates totalPaid cleanly', () {
      final entry = PaymentReportEntry(
        collectionId: 'col-1',
        receiptNumber: 'REC-1001',
        collectionDate: DateTime(2026, 11, 11, 10, 30),
        customerId: 'cust-1',
        customerName: 'முருகன் (Murugan)',
        customerPhone: '9876543210',
        areaName: 'G V PALEM',
        loanNumber: 'LN-101',
        amount: 1250,
        penalty: 50,
        paymentType: 'full',
        remainingBalance: 5000,
        collectorName: 'Ramesh',
        notes: 'Week 4 paid',
      );

      expect(entry.totalPaid, equals(1300));
    });

    testWidgets(
      'ExportService exports Tamil & Rupee details to PDF, Excel, and UTF-8 BOM CSV',
      (tester) async {
        await tester.runAsync(() async {
          final tempDir =
              await Directory.systemTemp.createTemp('vasool_export_test_');
          try {
            PathProviderPlatform.instance =
                _FakePathProviderPlatform(tempDir.path);

            final exportService = ExportService();
            final report = ExportReport(
              title: 'இன்றைய வசூல் அறிக்கை (Today Report)',
              subtitle: 'Period: 11 Nov 2026 - 11 Nov 2026 | Area: G V PALEM',
              summaryLines: const [
                'Customers Paid: 2',
                'Grand Total: ₹2,550',
              ],
              generatedAt: DateTime(2026, 11, 11, 10, 0),
              headers: const [
                '#',
                'Receipt',
                'Customer Name',
                'Phone',
                'Paid',
                'Penalty',
                'Total Paid',
                'Balance',
              ],
              rows: const [
                [
                  '1',
                  'REC-101',
                  'முருகன் (Murugan)',
                  '9876543210',
                  '₹1,250',
                  '₹50',
                  '₹1,300',
                  '₹5,000',
                ],
                [
                  '2',
                  'REC-102',
                  'லட்சுமி (Lakshmi)',
                  '9123456789',
                  '₹1,250',
                  '₹0',
                  '₹1,250',
                  '₹3,750',
                ],
              ],
            );

            // Verify assets load cleanly and PDF builds with NotoSans + NotoSansTamil
            final baseBytes = await rootBundle.load('assets/fonts/NotoSans.ttf');
            final tamilBytes =
                await rootBundle.load('assets/fonts/NotoSansTamil.ttf');
            expect(baseBytes.lengthInBytes, greaterThan(0));
            expect(tamilBytes.lengthInBytes, greaterThan(0));

            final pdfRes = await exportService.exportPdf(report);
            expect(File(pdfRes.filePath).existsSync(), isTrue);
            expect(pdfRes.bytes.length, greaterThan(1000));

            final csvRes = await exportService.exportCsv(report);
            expect(File(csvRes.filePath).existsSync(), isTrue);
            // Verify UTF-8 BOM prefix
            expect(csvRes.bytes.sublist(0, 3), equals([0xEF, 0xBB, 0xBF]));
            final csvText = utf8.decode(csvRes.bytes.sublist(3));
            expect(csvText, contains('முருகன் (Murugan)'));
            expect(csvText, contains('REC-101'));
            expect(csvText, contains('₹1,300'));

            final excelRes = await exportService.exportExcel(report);
            expect(File(excelRes.filePath).existsSync(), isTrue);
            expect(excelRes.bytes.length, greaterThan(500));
          } finally {
            if (await tempDir.exists()) {
              await tempDir.delete(recursive: true);
            }
          }
        });
      },
    );
  });
}
