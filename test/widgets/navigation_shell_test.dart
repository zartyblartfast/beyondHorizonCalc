import 'package:BeyondHorizonCalc/main.dart';
import 'package:BeyondHorizonCalc/widgets/calculator_form.dart';
import 'package:BeyondHorizonCalc/widgets/calculator/input_fields.dart';
import 'package:BeyondHorizonCalc/widgets/calculator/results_display.dart';
import 'package:BeyondHorizonCalc/navigation/tool_router.dart';
import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => rootBundle.clear());
  testWidgets('site title is an accessible heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const EarthCurvatureApp());
    await tester.pump();
    expect(
        tester
            .getSemantics(find.text('Beyond Horizon Calculator'))
            .hasFlag(SemanticsFlag.isHeader),
        isTrue);
    semantics.dispose();
  });

  testWidgets('real calculator edits and result survive tool switches',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const EarthCurvatureApp());
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump();
      if (find.text('Edit these values').evaluate().isNotEmpty) break;
    }
    await tester.tap(find.text('Edit these values'));
    await tester.pump();
    await tester.pump();
    final input = tester.widget<InputFields>(find.byType(InputFields));
    input.observerHeightController.text = '123';
    await tester.tap(find.text('Calculate visibility'));
    await tester.pump();
    final state = tester.state(find.byType(CalculatorForm));
    final result =
        tester.widget<ResultsDisplay>(find.byType(ResultsDisplay)).result;
    expect(result!.h1, 123);
    await tester.tap(find.text('Panoramic horizon'));
    await tester.pump();
    expect(find.byType(InputFields), findsNothing);
    final hiddenInput = find
        .descendant(
          of: find.byType(InputFields, skipOffstage: false),
          matching: find.byType(EditableText, skipOffstage: false),
          skipOffstage: false,
        )
        .first;
    expect(tester.widget<EditableText>(hiddenInput).focusNode.canRequestFocus,
        isFalse);
    await tester.tap(find.text('Beyond the horizon'));
    await tester.pump();
    expect(tester.state(find.byType(CalculatorForm)), same(state));
    expect(
        tester
            .widget<InputFields>(find.byType(InputFields))
            .observerHeightController
            .text,
        '123');
    expect(tester.widget<ResultsDisplay>(find.byType(ResultsDisplay)).result,
        same(result));
    await tester.binding.setSurfaceSize(const Size(320, 900));
    await tester.pump();
    expect(tester.takeException(), isNull);
    tester.binding.platformDispatcher.platformBrightnessTestValue =
        Brightness.dark;
    addTearDown(
        tester.binding.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('keyboard selects tool and reports a shareable route',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const EarthCurvatureApp());
    await tester.pump();
    final button = find.widgetWithText(TextButton, 'Panoramic horizon');
    Focus.of(tester.element(find.text('Panoramic horizon'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(find.text('The full panoramic horizon'), findsOneWidget);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final delegate = app.routerDelegate! as ToolRouter;
    expect(
        const ToolRouteParser()
            .restoreRouteInformation(delegate.currentConfiguration)
            .uri
            .path,
        '/panoramic-horizon/');
    expect(
        tester
            .getSemantics(find
                .ancestor(
                    of: button,
                    matching: find.byWidgetPredicate(
                        (w) => w is Semantics && w.properties.selected == true))
                .first)
            .hasFlag(SemanticsFlag.isSelected),
        isTrue);
    semantics.dispose();
  });
  testWidgets('320px banner separates actions from title without overflow',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const EarthCurvatureApp());
    await tester.pump();
    expect(
        tester.getTopLeft(find.text('Beyond Horizon Calculator')).dy,
        greaterThanOrEqualTo(
            tester.getBottomLeft(find.text('How it works')).dy + 8));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Panoramic horizon'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'direct route and browser route changes select the addressed tool',
      (tester) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        '/panoramic-horizon/';
    addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue);
    await tester.pumpWidget(const EarthCurvatureApp());
    await tester.pump();
    expect(find.text('The full panoramic horizon'), findsOneWidget);
    await tester.binding.handlePushRoute('/');
    await tester.pump();
    expect(find.byType(Form), findsOneWidget);
    await tester.binding.handlePushRoute('/panoramic-horizon/');
    await tester.pump();
    expect(find.byType(Form), findsNothing);
  });
  testWidgets('tool navigation selects an honest independent preview',
      (tester) async {
    await tester.pumpWidget(const EarthCurvatureApp());
    await tester.pump();
    expect(find.text('Beyond the horizon'), findsOneWidget);
    expect(
        find.text(
            'Calculate how much of a distant object is hidden by Earth’s curvature.'),
        findsOneWidget);
    await tester.tap(find.text('Panoramic horizon'));
    await tester.pump();
    expect(
        find.text(
            'Explore why horizontal curvature is hard to see, even from an airliner. Change your altitude and field of view to compare the views.'),
        findsOneWidget);
    expect(find.text('The full panoramic horizon'), findsOneWidget);
    expect(
        find.text(
            'Calculate how much of a distant object is hidden by Earth’s curvature.'),
        findsNothing);
    expect(find.byType(Form), findsNothing);
    await tester.tap(find.text('Beyond the horizon'));
    await tester.pump();
    expect(find.byType(Form), findsOneWidget);
  });
  testWidgets('shared banner keeps site identity and guide', (tester) async {
    await tester.pumpWidget(const EarthCurvatureApp());
    await tester.pump();
    expect(find.text('Beyond Horizon Calculator'), findsOneWidget);
    expect(find.text('Explore how Earth’s curvature shapes what you can see.'),
        findsOneWidget);
    expect(find.text('How it works'), findsOneWidget);
  });
}
