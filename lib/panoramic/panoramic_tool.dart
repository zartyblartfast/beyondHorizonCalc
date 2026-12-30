import 'package:flutter/material.dart';
import 'calculation.dart';
import 'globes.dart';
import 'observer_view.dart';
import 'lens_information.dart';
import 'calculations_panel.dart';

String grouped(num value) => value
    .round()
    .toString()
    .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');

class PanoramicTool extends StatefulWidget {
  const PanoramicTool({super.key, this.active = true});
  final bool active;
  @override
  State<PanoramicTool> createState() => _PanoramicToolState();
}

class _PanoramicToolState extends State<PanoramicTool> {
  double altitude = 35000, photoField = 90, windowDistance = 35;
  String place = 'London', view = 'photo';
  bool eyeLevel = false, chord = false;
  PanoramicCalculation get calculation => PanoramicCalculation(
      altitudeFt: altitude,
      view: view,
      photoWidthDeg: photoField,
      windowDistanceCm: windowDistance);
  Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Semantics(
          header: true,
          child: Text(text, style: Theme.of(context).textTheme.titleMedium)));
  @override
  Widget build(BuildContext context) {
    final a = calculation;
    return Center(
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading('Your altitude'),
                      Text('${grouped(altitude)} ft',
                          style: Theme.of(context).textTheme.titleLarge),
                      MergeSemantics(
                          child: Semantics(
                              label: 'Your altitude',
                              child: Slider(
                                  key: const Key('panoramic-altitude'),
                                  value: altitude,
                                  min: 10000,
                                  max: 100000,
                                  divisions: 180,
                                  label: '${grouped(altitude)} ft',
                                  semanticFormatterCallback: (v) =>
                                      '${grouped(v)} feet above mean sea level',
                                  onChanged: (v) =>
                                      setState(() => altitude = v)))),
                      const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [Text('10,000 ft'), Text('100,000 ft')]),
                      heading('The full panoramic horizon'),
                      Text(
                          '${(a.hiddenFraction * 100).toStringAsFixed(2)}% of the surface on this half of Earth lies beyond your horizon.',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      Wrap(spacing: 32, runSpacing: 12, children: [
                        Text(
                            'Surface within your horizon\n${(a.insideFraction * 100).toStringAsFixed(2)}%'),
                        Text(
                            'Distance across the horizon circle\n${grouped(a.circleDiameterKm)} km')
                      ]),
                      const SizedBox(height: 16),
                      PanoramicGlobes(
                          key: const Key('panoramic-globes'),
                          calculation: a,
                          place: place),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                          key: const Key('panoramic-map'),
                          value: validPanoramicPlace(place),
                          decoration: const InputDecoration(
                              labelText: 'Map centred on',
                              helperText:
                                  'Choose a familiar place to judge the scale.',
                              helperMaxLines: 2,
                              border: OutlineInputBorder()),
                          items: [
                            for (final p in panoramicPlaces)
                              DropdownMenuItem(value: p, child: Text(p))
                          ],
                          onChanged: (v) =>
                              setState(() => place = validPanoramicPlace(v))),
                      const SizedBox(height: 12),
                      const Text(
                          'The gold circle marks the horizon in every direction for an observer above its centre, at the selected altitude. It shows how far they could see across a smooth sea. Mountains beyond the circle may still rise into view.'),
                      const SizedBox(height: 8),
                      const ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          title: Text('Map sources',
                              style: TextStyle(fontSize: 14)),
                          children: [
                            Text(
                                'Orthographic maps: Natural Earth coastlines (1:10m) via QGIS; IANA city coordinates.',
                                style: TextStyle(fontSize: 12))
                          ]),
                      heading('Your view of the horizon'),
                      Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (final entry in {
                              'cabin': 'Cabin window',
                              'pilot': 'Cockpit'
                            }.entries)
                              ChoiceChip(
                                  label: Text(entry.value),
                                  selected: view == entry.key,
                                  onSelected: (_) =>
                                      setState(() => view = entry.key)),
                            Row(mainAxisSize: MainAxisSize.min, children: [
                              Flexible(
                                  child: ChoiceChip(
                                      label:
                                          const Text('Wide-angle photograph'),
                                      selected: view == 'photo',
                                      onSelected: (_) =>
                                          setState(() => view = 'photo'))),
                              LensInformation(active: widget.active)
                            ]),
                          ]),
                      if (view == 'cabin') ...[
                        const SizedBox(height: 12),
                        Text(
                            'Distance from your eyes to the window: ${windowDistance.toStringAsFixed(1)} cm'),
                        MergeSemantics(
                            child: Semantics(
                                label: 'Distance from your eyes to the window',
                                child: Slider(
                                    key: const Key('panoramic-window-distance'),
                                    value: windowDistance,
                                    min: 12.5,
                                    max: 60,
                                    divisions: 95,
                                    label:
                                        '${windowDistance.toStringAsFixed(1)} cm',
                                    semanticFormatterCallback: (v) =>
                                        '${v.toStringAsFixed(1)} centimetres from your eyes to the window',
                                    onChanged: (v) =>
                                        setState(() => windowDistance = v)))),
                        const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [Text('12.5 cm'), Text('60 cm')]),
                        const Text(
                            'This example uses a window 25 cm wide, with your eyes facing its centre. Move closer to see more of the horizon.'),
                      ],
                      if (view == 'photo') ...[
                        const SizedBox(height: 12),
                        Text('Width of view: ${photoField.round()}°'),
                        MergeSemantics(
                            child: Semantics(
                                label: 'Width of view',
                                child: Slider(
                                    key: const Key('panoramic-photo-field'),
                                    value: photoField,
                                    min: 40,
                                    max: 120,
                                    divisions: 16,
                                    label: '${photoField.round()}°',
                                    semanticFormatterCallback: (v) =>
                                        '${v.round()} degrees',
                                    onChanged: (v) =>
                                        setState(() => photoField = v)))),
                        const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [Text('40°'), Text('120°')]),
                        const Text(
                            'Simulated with a level camera and no lens distortion.'),
                      ] else
                        Text(
                            'Width of view: ${a.fieldDeg.toStringAsFixed(1)}°'),
                      if (view == 'pilot')
                        const Text(
                            'This example shows a 90° view across the windscreen. The window posts block parts of the horizon.'),
                      const Text(
                          'The angle from the left edge of the view to the right. A larger angle shows more of the horizon.'),
                      const SizedBox(height: 12),
                      ObserverView(
                          calculation: a, eyeLevel: eyeLevel, chord: chord),
                      CheckboxListTile(
                          key: const Key('panoramic-eye'),
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text('Show eye level'),
                          value: eyeLevel,
                          onChanged: (v) =>
                              setState(() => eyeLevel = v ?? false)),
                      CheckboxListTile(
                          key: const Key('panoramic-chord'),
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text('Compare with a straight line'),
                          value: chord,
                          onChanged: (v) => setState(() => chord = v ?? false)),
                      if (chord) ...[
                        heading('How much does the horizon curve?'),
                        Text.rich(TextSpan(children: [
                          const TextSpan(
                              text:
                                  'Imagine printing this view so the red line is 20 cm long. The horizon would rise '),
                          TextSpan(
                              text: '${a.riseMm.toStringAsFixed(2)} mm',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          const TextSpan(text: ' above it at the centre.'),
                        ])),
                      ],
                      const SizedBox(height: 16),
                      Wrap(spacing: 32, runSpacing: 12, children: [
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Distance to the horizon'),
                              Text('${grouped(a.distanceKm)} km')
                            ]),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Angle below eye level'),
                              Text('${a.dipDeg.toStringAsFixed(2)}°')
                            ])
                      ]),
                      const SizedBox(height: 12),
                      const Text(
                          'The distance is measured straight from your eyes to the horizon. The angle tells you how far below eye level the horizon sits.'),
                      const SizedBox(height: 16),
                      const Text(
                          'These calculations use a spherical Earth with a radius of 6,371 km and a smooth sea surface. They leave out mountains and the bending of light through the atmosphere.'),
                      const SizedBox(height: 16),
                      CalculationsPanel(calculation: a),
                      const PanoramicExplanations(),
                    ]))));
  }
}
