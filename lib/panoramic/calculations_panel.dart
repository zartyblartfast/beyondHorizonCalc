import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'calculation.dart';
import 'download_stub.dart' if (dart.library.js_interop) 'download_web.dart';

class CalculationsPanel extends StatelessWidget {
  const CalculationsPanel({super.key, required this.calculation});
  final PanoramicCalculation calculation;
  Widget equation(String label, String formula, String substitution) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        SelectableText(formula),
        SelectableText(substitution)
      ]));
  Future<void> download(
      BuildContext context, String filename, String mime) async {
    try {
      final data = await rootBundle.load('assets/panoramic/$filename');
      savePanoramicFile(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          filename,
          mime);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not download $filename: $error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = calculation,
        h = a.altitudeKm.toStringAsFixed(6),
        d = a.distanceKm.toStringAsFixed(6),
        field = a.fieldDeg.toStringAsFixed(6),
        s = a.riseFraction.toStringAsFixed(9),
        f = a.centreRangeMm.toStringAsFixed(6),
        edge = a.edgeRangeMm.toStringAsFixed(6);
    return ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: const Text('Show calculations'),
        children: [
          Align(
              alignment: Alignment.centerLeft,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                        'Inputs and assumptions: spherical Earth R = 6,371 km; altitude is eye/camera height above mean sea level. Straight light rays, smooth sea surface, no terrain and no atmospheric refraction. Trigonometric functions use radians; angles below are shown in degrees.'),
                    Text(
                        'View: ${a.view == 'photo' ? 'Wide-angle photograph' : a.view == 'pilot' ? 'Cockpit' : 'Cabin window'}; altitude ${a.altitudeFt.round()} ft; horizontal field $field°.'),
                    equation(
                        'Your altitude (h)',
                        'h = altitudeFt × 0.0003048 km/ft',
                        '${a.altitudeFt.round()} × 0.0003048 = $h km'),
                    equation(
                        'Distance to the horizon (d)',
                        'd = √[h × (2R + h)]',
                        '√[$h × (2 × 6371 + $h)] = $d km'),
                    equation(
                        'Horizon dip angle (δ)',
                        'δ = atan(d/R), equivalently acos(R/(R+h))',
                        'atan($d / 6371) = ${a.dipDeg.toStringAsFixed(6)}°'),
                    equation(
                        'Horizontal field of view (F)',
                        a.view == 'cabin'
                            ? 'F = 2 × atan(12.5 / distanceFromWindowCm)'
                            : (a.view == 'pilot'
                                ? 'Fixed illustrative full windscreen span'
                                : 'Selected level rectilinear photograph span'),
                        a.view == 'cabin'
                            ? '2 × atan(12.5 / ${a.windowDistanceCm}) = $field°'
                            : 'F = $field°'),
                    const Text(
                        'The straight line joining the two ends is called the chord. The gap between that line and the horizon at the centre is called the sagitta.'),
                    equation(
                        'Centre rise as a share of the chord',
                        's = ½ × (d/R) × tan(F/4)',
                        '½ × ($d / 6371) × tan($field° / 4) = $s = ${(100 * a.riseFraction).toStringAsFixed(6)}%'),
                    equation('Rise on a 20 cm chord', 'rise = 200 mm × s',
                        '200 × $s = ${a.riseMm.toStringAsFixed(6)} mm'),
                    ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: const Text('How is the curve drawn?'),
                        children: [
                          Align(
                              alignment: Alignment.centerLeft,
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                        'The horizon forms a circle around you on Earth’s surface. You are above the plane of that circle, looking slightly down towards it. Across the view ahead, its edge forms a shallow arch.\n\nThe drawing uses your altitude and the width of your view to calculate that arch.'),
                                    const SelectableText(
                                        'For clear opening width W: f = (W/2) / tan(F/2). At horizontal offset x: y = eyeLevelY + (d/R) × √(f² + x²). Horizontal and vertical scales are identical. Cabin W is the actual clear window opening; cockpit W includes the posts.'),
                                    equation(
                                        'Focal length on the 200 mm reference chord',
                                        'f = 100 / tan(F/2)',
                                        '100 / tan($field° / 2) = $f mm'),
                                    equation(
                                        'Horizontal distance to either end',
                                        'B = √(f² + 100²)',
                                        '√($f² + 100²) = $edge mm'),
                                    equation(
                                        'Centre drop below eye level',
                                        'centreDrop = (d/R) × f',
                                        '($d / 6371) × $f = ${a.centreDropMm.toStringAsFixed(6)} mm'),
                                    equation(
                                        'Endpoint drop below eye level',
                                        'edgeDrop = (d/R) × B',
                                        '($d / 6371) × $edge = ${a.edgeDropMm.toStringAsFixed(6)} mm'),
                                    equation(
                                        'Sagitta check',
                                        'rise = edgeDrop − centreDrop',
                                        '${a.edgeDropMm.toStringAsFixed(6)} − ${a.centreDropMm.toStringAsFixed(6)} = ${a.riseMm.toStringAsFixed(6)} mm'),
                                    const SourceLink('Horizon dip geometry',
                                        'https://aty.sdsu.edu/explain/atmos_refr/dip.html'),
                                    const SourceLink('Photographic projections',
                                        'https://ptgui.com/man/projections.html'),
                                  ]))
                        ]),
                    ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title:
                            const Text('Horizon circle and area on the globe'),
                        children: [
                          Align(
                              alignment: Alignment.centerLeft,
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    equation(
                                        'Horizon circle diameter (D)',
                                        'D = 2R × d / (R+h)',
                                        '2 × 6371 × $d / (6371 + $h) = ${a.circleDiameterKm.toStringAsFixed(6)} km'),
                                    equation(
                                        'Inside the gold circle',
                                        '100 × h / (R+h)',
                                        '100 × $h / (6371 + $h) = ${(100 * a.insideFraction).toStringAsFixed(6)}% of the hemisphere surface'),
                                    equation(
                                        'Beyond the horizon',
                                        '100 × R / (R+h)',
                                        '100 × 6371 / (6371 + $h) = ${(100 * a.hiddenFraction).toStringAsFixed(6)}% of the hemisphere surface'),
                                    equation(
                                        'Gold radius on the globe',
                                        'goldRadius = globeRadius × D / (2R)',
                                        'globeRadius × ${a.circleDiameterKm.toStringAsFixed(6)} / (2 × 6371) = globeRadius × ${(a.circleDiameterKm / (2 * a.radiusKm)).toStringAsFixed(9)}; multiply by 10 in the enlargement.'),
                                  ]))
                        ]),
                    ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: const Text('View calculation code'),
                        children: const [
                          Text(
                              'Readable JavaScript reference. The native Dart port uses the host’s 6,371 km Earth radius and exact geometric dip, verified against every supported reference setting.'),
                          _CalculationSource()
                        ]),
                    Wrap(spacing: 12, children: [
                      TextButton.icon(
                          icon: const Icon(Icons.download),
                          label: const Text('Download calculation code (.js)'),
                          onPressed: () => download(context,
                              'Horizon-calculations.js', 'text/javascript')),
                      TextButton.icon(
                          icon: const Icon(Icons.download),
                          label: const Text('Download spreadsheet (.xlsx)'),
                          onPressed: () => download(
                              context,
                              'Horizon-calculations.xlsx',
                              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'))
                    ]),
                    const Text(
                        'The spreadsheet starts at 35,000 ft. Change cells C6 to C8 to try another altitude or view.'),
                  ]))
        ]);
  }
}

// Start loading only when the collapsed source panel mounts, so its
// FutureBuilder is listening before an asset-load failure can complete.
class _CalculationSource extends StatefulWidget {
  const _CalculationSource();

  @override
  State<_CalculationSource> createState() => _CalculationSourceState();
}

class _CalculationSourceState extends State<_CalculationSource> {
  late final Future<String> source =
      rootBundle.loadString('assets/panoramic/Horizon-calculations.js');

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
      future: source,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text(
              'Calculation source unavailable. Please reload and try again.');
        }
        return snapshot.hasData
            ? SelectableText(snapshot.data!,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12))
            : const Text('Loading source…');
      });
}

class SourceLink extends StatelessWidget {
  const SourceLink(this.label, this.url, {super.key});
  final String label, url;
  @override
  Widget build(BuildContext context) => TextButton(
      onPressed: () async {
        if (!await launchUrl(Uri.parse(url)) && context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Could not open $url')));
        }
      },
      child: Text(label));
}

class PanoramicExplanations extends StatelessWidget {
  const PanoramicExplanations({super.key});
  @override
  Widget build(BuildContext context) => const Column(children: [
        ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text('What did the researcher see at 35,000 ft?'),
            children: [
              Text(
                  'David K. Lynch reported that, with a clear, unobstructed horizon, below about 60° he could not see the curve; at 90° or wider he could see a slight curve. What you can make out also depends on how clear the horizon is and your eyesight.'),
              SourceLink('D. K. Lynch · Applied Optics (2008)',
                  'https://doi.org/10.1364/AO.47.000H39'),
            ]),
        ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text('How we notice a curve'),
            children: [
              Text(
                  'We see fine detail best where we look directly, but we can also notice curves towards the edges of our vision.'),
              SourceLink('D. Whitaker and colleagues · Vision Research (1993)',
                  'https://pubmed.ncbi.nlm.nih.gov/8273288/'),
            ]),
      ]);
}
