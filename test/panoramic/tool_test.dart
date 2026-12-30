import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:BeyondHorizonCalc/main.dart';

void main() {
  setUp(() => rootBundle.clear());
  testWidgets('browser route changes dismiss lens overlay from hidden tool',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1100, 2500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const EarthCurvatureApp());
    await tester.pump();
    await tester.tap(find.text('Panoramic horizon'));
    await tester.pump();
    await tester.tap(find.byTooltip('Is this a fisheye view?'));
    await tester.pump();
    expect(find.text('Straight grid'), findsOneWidget);
    await tester.binding.handlePushRoute('/');
    await tester.pump();
    await tester.pump();
    expect(find.text('Straight grid'), findsNothing);
  });
  testWidgets('native globe comes first and altitude updates exact results',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1100, 2500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const EarthCurvatureApp());
    await tester.pump();
    await tester.tap(find.text('Panoramic horizon'));
    await tester.pump();
    expect(
        find.text(
            '99.83% of the surface on this half of Earth lies beyond your horizon.'),
        findsOneWidget);
    expect(find.text('10× enlargement'), findsOneWidget);
    final slider =
        tester.widget<Slider>(find.byKey(const Key('panoramic-altitude')));
    expect(slider.min, 10000);
    expect(slider.max, 100000);
    expect(slider.divisions, 180);
    expect(slider.value, 35000);
    slider.onChanged!(100000);
    await tester.pump();
    expect(find.text('624 km'), findsOneWidget);
    expect(find.text('5.59°'), findsOneWidget);
    expect(find.text('London'), findsOneWidget);
    final menu = tester
        .widget<DropdownButton<String>>(find.byType(DropdownButton<String>));
    expect(menu.items!.map((e) => e.value).toList(), [
      'Auckland',
      'Buenos Aires',
      'Cairo',
      'London',
      'New York',
      'Singapore',
      'Sydney',
      'Tokyo',
      'Vancouver'
    ]);
    expect(tester.getTopLeft(find.byKey(const Key('panoramic-globes'))).dy,
        lessThan(tester.getTopLeft(find.text('Wide-angle photograph')).dy));
    await tester.tap(find.text('Beyond the horizon'));
    await tester.pump();
    await tester.tap(find.text('Panoramic horizon'));
    await tester.pump();
    expect(
        tester
            .widget<Slider>(find.byKey(const Key('panoramic-altitude')))
            .value,
        100000);
    expect(tester.takeException(), isNull);
  });
}
