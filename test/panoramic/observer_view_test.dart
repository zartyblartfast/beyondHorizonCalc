import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:BeyondHorizonCalc/panoramic/calculation.dart';
import 'package:BeyondHorizonCalc/panoramic/observer_view.dart';
import 'package:BeyondHorizonCalc/panoramic/panoramic_tool.dart';

void main() {
  testWidgets('each slider has an accessible name and unit-bearing value',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.binding.setSurfaceSize(const Size(800, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: PanoramicTool()))));
    await tester.pump();
    expect(
        tester.getSemantics(find.byKey(const Key('panoramic-altitude'))).label,
        'Your altitude');
    expect(
        tester
            .getSemantics(find.byKey(const Key('panoramic-photo-field')))
            .label,
        'Width of view');
    await tester.tap(find.text('Cabin window'));
    await tester.pump();
    expect(
        tester
            .getSemantics(find.byKey(const Key('panoramic-window-distance')))
            .label,
        'Distance from your eyes to the window');
    semantics.dispose();
  });
  test('rendered endpoints use clear opening and identical x/y scale', () {
    for (final width in [288.0, 700.0, 968.0]) {
      for (final view in ['cabin', 'pilot', 'photo']) {
        for (final field in [40.0, 120.0]) {
          for (final cm in [12.5, 60.0]) {
            final a = PanoramicCalculation(
                altitudeFt: 100000,
                view: view,
                photoWidthDeg: field,
                windowDistanceCm: cm);
            final g =
                ObserverGeometry(Size(width, math.max(202, width * .55)), a);
            expect((g.edgeY - g.centreY) / (2 * g.halfSpan),
                closeTo(a.riseFraction, 1e-12));
            expect(g.edgeY, lessThan(g.size.height));
            expect(g.halfSpan, lessThanOrEqualTo(width / 2));
            expect(
                g.focal,
                closeTo(
                    g.halfSpan / math.tan(a.fieldDeg * math.pi / 360), 1e-10));
          }
        }
      }
    }
  });
  testWidgets(
      'independent guides and preserved view settings with mobile extremes',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: PanoramicTool()))));
    await tester.pump();
    expect(find.text('How much does the horizon curve?'), findsNothing);
    final eye = find.byKey(const Key('panoramic-eye'));
    final chord = find.byKey(const Key('panoramic-chord'));
    expect(tester.widget<CheckboxListTile>(eye).value, false);
    expect(tester.widget<CheckboxListTile>(chord).value, false);
    tester.widget<CheckboxListTile>(chord).onChanged!(true);
    await tester.pump();
    expect(
        find.textContaining('rise 2.40 mm above it at the centre.',
            findRichText: true),
        findsOneWidget);
    expect(tester.widget<CheckboxListTile>(eye).value, false);
    tester
        .widget<Slider>(find.byKey(const Key('panoramic-photo-field')))
        .onChanged!(120);
    await tester.pump();
    await tester.tap(find.text('Cabin window'));
    await tester.pump();
    expect(find.text('Width of view: 39.3°'), findsOneWidget);
    tester
        .widget<Slider>(find.byKey(const Key('panoramic-window-distance')))
        .onChanged!(60);
    tester
        .widget<Slider>(find.byKey(const Key('panoramic-altitude')))
        .onChanged!(100000);
    await tester.pump();
    await tester.tap(find.text('Cockpit'));
    await tester.pump();
    expect(
        find.textContaining('rise 4.06 mm above it at the centre.',
            findRichText: true),
        findsOneWidget);
    await tester.tap(find.text('Wide-angle photograph'));
    await tester.pump();
    expect(
        tester
            .widget<Slider>(find.byKey(const Key('panoramic-photo-field')))
            .value,
        120);
    await tester.tap(find.text('Cabin window'));
    await tester.pump();
    expect(
        tester
            .widget<Slider>(find.byKey(const Key('panoramic-window-distance')))
            .value,
        60);
    tester.widget<CheckboxListTile>(eye).onChanged!(true);
    tester.widget<CheckboxListTile>(chord).onChanged!(false);
    await tester.pump();
    expect(find.text('How much does the horizon curve?'), findsNothing);
    expect(tester.widget<CheckboxListTile>(eye).value, true);
    // Let the binding report any layout exceptions with their widget tree.
  });
}
