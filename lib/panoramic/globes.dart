import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'calculation.dart';

const panoramicPlaces = [
  'Auckland',
  'Buenos Aires',
  'Cairo',
  'London',
  'New York',
  'Singapore',
  'Sydney',
  'Tokyo',
  'Vancouver'
];
String validPanoramicPlace(String? place) =>
    panoramicPlaces.contains(place) ? place! : 'London';

/// Original Natural Earth / QGIS orthographic paths, not a network map.
class PanoramicGlobes extends StatefulWidget {
  const PanoramicGlobes(
      {super.key, required this.calculation, required this.place});
  final PanoramicCalculation calculation;
  final String place;
  @override
  State<PanoramicGlobes> createState() => _PanoramicGlobesState();
}

class _PanoramicGlobesState extends State<PanoramicGlobes> {
  late final Future<Map<String, dynamic>> atlas = rootBundle
      .loadString('assets/panoramic/atlas.json')
      .then((s) => jsonDecode(s) as Map<String, dynamic>);
  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
      future: atlas,
      builder: (context, snapshot) {
        final a = widget.calculation;
        final place = validPanoramicPlace(widget.place);
        final coasts = snapshot.data?[place] as Map<String, dynamic>?;
        const r = 213.0;
        final gold = r * a.circleDiameterKm / (2 * a.radiusKm);
        final svg =
            '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 450">
<defs><clipPath id="disc"><circle cx="220" cy="220" r="213"/></clipPath><clipPath id="detail"><rect x="567" y="7" width="426" height="426" rx="9"/></clipPath>
<radialGradient id="water"><stop stop-color="#34698c"/><stop offset="1" stop-color="#123451"/></radialGradient></defs>
<circle cx="220" cy="220" r="213" fill="url(#water)"/>
<g clip-path="url(#disc)"><g transform="translate(220 220) scale(.213)"><path d="${coasts?['world'] ?? ''}" fill="#89b4bf" stroke="#89b4bf" stroke-width="2.5"/><path d="${coasts?['grid'] ?? ''}" fill="none" stroke="#c6e4e6" stroke-width="6" opacity=".29"/></g></g>
<path d="M241.3 198.7L570 14M241.3 241.3L570 426" fill="none" stroke="#8ab2c6" stroke-width="2"/>
<rect x="198.7" y="198.7" width="42.6" height="42.6" fill="none" stroke="#eaf7ff"/>
<g clip-path="url(#detail)"><rect x="567" y="7" width="426" height="426" fill="#265371"/><g transform="translate(780 220) scale(.213)"><path d="${coasts?['local'] ?? ''}" fill="#a6c7c8" stroke="#a6c7c8" stroke-width="1.4"/></g></g>
<circle cx="220" cy="220" r="$gold" fill="#ffcc4b" stroke="#503808" stroke-width="2"/>
<circle cx="780" cy="220" r="${10 * gold}" fill="#ffcc4b" fill-opacity=".38" stroke="#ffcc4b" stroke-width="3"/>
<circle cx="780" cy="220" r="4" fill="white"/><circle cx="780" cy="220" r="2" fill="#162f44"/>
</svg>''';
        return Column(children: [
          Semantics(
              image: true,
              label:
                  'Map centred on $place. Full horizon circle, diameter ${a.circleDiameterKm.round()} km. Detail enlarged ten times; observer marked at its centre.',
              child: AspectRatio(
                  aspectRatio: 1000 / 450, child: SvgPicture.string(svg))),
          const Row(children: [
            Expanded(
                child:
                    Text('Earth · R = 6,371 km', textAlign: TextAlign.center)),
            Expanded(
                child: Text('10× enlargement', textAlign: TextAlign.center))
          ]),
          if (snapshot.hasError)
            const Text(
                'Map backdrop unavailable. Horizon circles remain to scale.'),
        ]);
      });
}
