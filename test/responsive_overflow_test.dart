import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_pro/core/widgets/responsive_bottom_sheet.dart';
import 'package:vasool_pro/core/widgets/responsive_dialog.dart';
import 'package:vasool_pro/core/widgets/responsive_info_row.dart';

void main() {
  const screenSizes = [
    Size(320, 533), // Ultra-compact 320dp
    Size(360, 640), // Standard 360dp Android
    Size(411, 891), // Modern high-res Android
  ];

  const textScaleFactors = [1.0, 1.25, 1.5];

  group('Responsive Layout Architecture Tests', () {
    for (final size in screenSizes) {
      for (final scale in textScaleFactors) {
        testWidgets(
          'ResponsiveBottomSheet renders with zero overflow on ${size.width}x${size.height} at scale $scale',
          (tester) async {
            tester.view.physicalSize = size * tester.view.devicePixelRatio;

            await tester.pumpWidget(
              MaterialApp(
                home: Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(scale),
                      size: size,
                    ),
                    child: Scaffold(
                      body: Center(
                        child: ElevatedButton(
                          onPressed: () {
                            ResponsiveBottomSheet.show(
                              context: context,
                              title: 'வசூல் பகுதியைத் தேர்ந்தெடு (Select Collection Area)',
                              titleIcon: Icons.location_on,
                              actionButton: ElevatedButton(
                                onPressed: () {},
                                child: const Text('+ புதிய பகுதி சேர்க்க (Add New Area)'),
                              ),
                              builder: (ctx) => Column(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(
                                  15,
                                  (i) => ListTile(
                                    leading: const Icon(Icons.storefront),
                                    title: Text('பகுதி / ஏரியா $i: மிக நீண்ட தெரு பெயர் விபரம்'),
                                    subtitle: Text('பாதை வரிசை: $i • 12 வாடிக்கையாளர்கள்'),
                                    trailing: const Icon(Icons.check),
                                  ),
                                ),
                              ),
                            );
                          },
                          child: const Text('Open Sheet'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );

            await tester.tap(find.text('Open Sheet'));
            await tester.pumpAndSettle();

            // Verify no RenderFlex exception occurred
            expect(tester.takeException(), isNull);

            // Verify the header is rendered safely
            expect(find.textContaining('வசூல் பகுதியைத் தேர்ந்தெடு'), findsOneWidget);
            // Verify close button is present
            expect(find.byIcon(Icons.close), findsOneWidget);

            addTearDown(() {
              tester.view.resetPhysicalSize();
            });
          },
        );

        testWidgets(
          'ResponsiveDialog renders with zero overflow on ${size.width}x${size.height} at scale $scale',
          (tester) async {
            tester.view.physicalSize = size * tester.view.devicePixelRatio;

            await tester.pumpWidget(
              MaterialApp(
                home: Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(scale),
                      size: size,
                    ),
                    child: Scaffold(
                      body: Center(
                        child: ElevatedButton(
                          onPressed: () {
                            ResponsiveDialog.show(
                              context: context,
                              title: 'புதிய பகுதி சேர்க்க (New Area)',
                              titleIcon: Icons.add_location_alt,
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('பகுதி / தெரு பெயர்:'),
                                  const SizedBox(height: 6),
                                  const TextField(decoration: InputDecoration(hintText: 'எ.கா: மேலத்தெரு')),
                                  const SizedBox(height: 14),
                                  const Text('வழக்கமான வசூல் நாள்:'),
                                  const SizedBox(height: 6),
                                  DropdownButtonFormField<int>(
                                    initialValue: 1,
                                    isExpanded: true,
                                    items: const [
                                      DropdownMenuItem(value: 1, child: Text('திங்கள் (Mon)')),
                                      DropdownMenuItem(value: 2, child: Text('செவ்வாய் (Tue)')),
                                    ],
                                    onChanged: (_) {},
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(onPressed: () {}, child: const Text('ரத்து')),
                                FilledButton(onPressed: () {}, child: const Text('சேமி')),
                              ],
                            );
                          },
                          child: const Text('Open Dialog'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );

            await tester.tap(find.text('Open Dialog'));
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
            expect(find.textContaining('புதிய பகுதி சேர்க்க'), findsOneWidget);

            addTearDown(() {
              tester.view.resetPhysicalSize();
            });
          },
        );

        testWidgets(
          'ResponsiveInfoRow wraps safely without right overflow on ${size.width}x${size.height} at scale $scale',
          (tester) async {
            tester.view.physicalSize = size * tester.view.devicePixelRatio;

            await tester.pumpWidget(
              MaterialApp(
                home: MediaQuery(
                  data: MediaQueryData(
                    size: size,
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: const Scaffold(
                    body: Column(
                      children: [
                        ResponsiveInfoRow(
                          label: 'மிக நீண்ட வாடிக்கையாளர் பெயர் (Customer Full Name)',
                          value: 'சுவாமிநாதன் இராமச்சந்திரன் பிள்ளை (Swaminathan Ramachandran)',
                          isBold: true,
                        ),
                        ResponsiveInfoRow(
                          label: 'மொத்த தவணைத் தொகை (Total Due Amount)',
                          value: '₹ 1,50,000.00',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );

            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            addTearDown(() {
              tester.view.resetPhysicalSize();
            });
          },
        );
      }
    }
  });
}
