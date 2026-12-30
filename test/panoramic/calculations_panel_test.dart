import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:BeyondHorizonCalc/panoramic/calculation.dart';
import 'package:BeyondHorizonCalc/panoramic/calculations_panel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:BeyondHorizonCalc/panoramic/panoramic_tool.dart';
import 'package:BeyondHorizonCalc/panoramic/globes.dart';

void main() {
  testWidgets('missing calculation source reports failure instead of loading',
      (tester) async {
    rootBundle.clear();
    tester.binding.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (_) async => null);
    addTearDown(() {
      tester.binding.defaultBinaryMessenger
          .setMockMessageHandler('flutter/assets', null);
      rootBundle.clear();
    });
    await tester.binding.setSurfaceSize(const Size(800, 4000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
                child:
                    CalculationsPanel(calculation: PanoramicCalculation())))));
    await tester.tap(find.text('Show calculations'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View calculation code'));
    await tester.pumpAndSettle();
    expect(
        find.text(
            'Calculation source unavailable. Please reload and try again.'),
        findsOneWidget);
    expect(find.text('Loading source…'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  test('unknown and stale locations fall back to London', () {
    expect(validPanoramicPlace('Isle of Man'), 'London');
    expect(validPanoramicPlace(null), 'London');
    expect(validPanoramicPlace('Tokyo'), 'Tokyo');
  });
  testWidgets(
      'optional calculations show live substitutions and readable downloads',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 4000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: PanoramicTool()))));
    await tester.pump();
    expect(find.text('Download calculation code (.js)'), findsNothing);
    await tester.tap(find.text('Show calculations'));
    await tester.pumpAndSettle();
    expect(find.text('Download calculation code (.js)'), findsOneWidget);
    expect(find.text('Download spreadsheet (.xlsx)'), findsOneWidget);
    expect(
        find.text(
            'The straight line joining the two ends is called the chord. The gap between that line and the horizon at the centre is called the sagitta.'),
        findsOneWidget);
    expect(
        find.text(
            'The spreadsheet starts at 35,000 ft. Change cells C6 to C8 to try another altitude or view.'),
        findsOneWidget);
    expect(find.textContaining('35000 × 0.0003048 = 10.668000 km'),
        findsOneWidget);
    tester
        .widget<Slider>(find.byKey(const Key('panoramic-altitude')))
        .onChanged!(100000);
    await tester.pump();
    expect(find.textContaining('100000 × 0.0003048 = 30.480000 km'),
        findsOneWidget);
    expect(find.textContaining('√[30.480000 × (2 × 6371 + 30.480000)]'),
        findsOneWidget);
    await tester.tap(find.text('How is the curve drawn?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('y = eyeLevelY + (d/R) × √(f² + x²)'),
        findsOneWidget);
    await tester.tap(find.text('Horizon circle and area on the globe'));
    await tester.pumpAndSettle();
    expect(find.textContaining('= 1241.944832 km'), findsOneWidget);
    expect(
        find.text('What did the researcher see at 35,000 ft?'), findsOneWidget);
    expect(find.text('How we notice a curve'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
