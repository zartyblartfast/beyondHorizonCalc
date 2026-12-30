import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:BeyondHorizonCalc/panoramic/panoramic_tool.dart';

void main() {
  testWidgets(
      'lens information is separate, hoverable, pinnable and dismissible',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: PanoramicTool()))));
    await tester.pump();
    final info = find.byTooltip('Is this a fisheye view?');
    expect(info, findsOneWidget);
    expect(
        find.text(
            'No. This simulation has no lens distortion. Straight lines stay straight, even at the edges.'),
        findsNothing);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(info));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Straight grid'), findsOneWidget);
    expect(find.text('Same grid through a fisheye lens'), findsOneWidget);
    await tester.tap(info);
    await mouse.moveTo(const Offset(5, 5));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Straight grid'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.text('Straight grid'), findsNothing);
    await tester.tap(info);
    await tester.pump();
    await tester.tap(find.byTooltip('Close lens information'));
    await tester.pump();
    expect(find.text('Straight grid'), findsNothing);
    Focus.of(tester.element(info)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(find.text('Straight grid'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pump();
    expect(find.text('Straight grid'), findsNothing);
    expect(
        tester
            .widget<ChoiceChip>(
                find.widgetWithText(ChoiceChip, 'Wide-angle photograph'))
            .selected,
        true);
    await mouse.removePointer();
    expect(tester.takeException(), isNull);
  });
}
