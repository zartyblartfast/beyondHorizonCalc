import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:BeyondHorizonCalc/panoramic/panoramic_tool.dart';

void main() {
  testWidgets(
      'plain-language results, dynamic print comparison and map credits',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1100, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: PanoramicTool()))));
    await tester.pumpAndSettle();
    expect(
        find.text(
            '99.83% of the surface on this half of Earth lies beyond your horizon.'),
        findsOneWidget);
    expect(
        find.text(
            'The gold circle marks the horizon in every direction for an observer above its centre, at the selected altitude. It shows how far they could see across a smooth sea. Mountains beyond the circle may still rise into view.'),
        findsOneWidget);
    expect(find.text('Your view of the horizon'), findsOneWidget);
    expect(find.text('Width of view: 90°'), findsOneWidget);
    expect(find.textContaining('Orthographic maps:'), findsNothing);
    await tester.tap(find.text('Map sources'));
    await tester.pumpAndSettle();
    expect(
        find.text(
            'Orthographic maps: Natural Earth coastlines (1:10m) via QGIS; IANA city coordinates.'),
        findsOneWidget);
    await tester.tap(find.byKey(const Key('panoramic-chord')));
    await tester.pumpAndSettle();
    expect(find.text('How much does the horizon curve?'), findsOneWidget);
    expect(
        find.text(
            'Imagine printing this view so the red line is 20 cm long. The horizon would rise 2.40 mm above it at the centre.',
            findRichText: true),
        findsOneWidget);
    expect(find.textContaining('of the chord length'), findsNothing);
    tester
        .widget<Slider>(find.byKey(const Key('panoramic-altitude')))
        .onChanged!(100000);
    await tester.pump();
    expect(
        find.text(
            'Imagine printing this view so the red line is 20 cm long. The horizon would rise 4.06 mm above it at the centre.',
            findRichText: true),
        findsOneWidget);
    expect(find.text('624 km'), findsOneWidget);
    expect(find.text('5.59°'), findsOneWidget);
    await tester.tap(find.text('Cabin window'));
    await tester.pump();
    expect(find.text('Distance from your eyes to the window: 35.0 cm'),
        findsOneWidget);
    expect(
        find.text(
            'This example uses a window 25 cm wide, with your eyes facing its centre. Move closer to see more of the horizon.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
