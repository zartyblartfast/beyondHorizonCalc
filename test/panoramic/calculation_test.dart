import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:BeyondHorizonCalc/panoramic/calculation.dart';

void main() {
  test('rejects invalid inputs but accepts sea level and finite edge views',
      () {
    for (final ft in [-1.0, 100500.0, double.nan, double.infinity]) {
      expect(() => PanoramicCalculation(altitudeFt: ft), throwsRangeError);
    }
    for (final field in [0.0, 180.0, double.nan, double.infinity]) {
      expect(
          () => PanoramicCalculation(photoWidthDeg: field), throwsRangeError);
    }
    for (final cm in [0.0, -1.0, double.nan, double.infinity]) {
      expect(() => PanoramicCalculation(view: 'cabin', windowDistanceCm: cm),
          throwsRangeError);
    }
    expect(() => PanoramicCalculation(view: 'unknown'), throwsRangeError);
    expect(PanoramicCalculation(altitudeFt: 0).riseMm, 0);
    expect(PanoramicCalculation(altitudeFt: 0).hiddenFraction, 1);
    for (final ft in [1e-10, 1.0, 100000.0]) {
      for (final field in [0.001, 179.999]) {
        final a = PanoramicCalculation(altitudeFt: ft, photoWidthDeg: field);
        expect(a.values.values.every((v) => v.isFinite), isTrue);
        expect(a.dipDeg, closeTo(math.atan(a.slope) * 180 / math.pi, 1e-9));
      }
    }
  });
  test('Dart geometry agrees with all 20634 JS reference combinations', () {
    final reference = Process.runSync('node', [
      '-e',
      r'''
const {panoramicHorizon:p}=require('./assets/panoramic/Horizon-calculations.js');
const views=[{view:'pilot'}];
for(let cm=12.5;cm<=60;cm+=.5)views.push({view:'cabin',windowDistanceCm:cm});
for(let f=40;f<=120;f+=5)views.push({view:'photo',photoWidthDeg:f});
const rows=[];
for(let ft=10000;ft<=100000;ft+=500)for(const v of views){
 const a=p({...v,altitudeFt:ft}); delete a.dropBelowLevel;
 rows.push([v,a]);
}
console.log(JSON.stringify(rows));
'''
    ]);
    expect(reference.exitCode, 0, reason: reference.stderr.toString());
    final rows = jsonDecode(reference.stdout as String) as List;
    expect(rows.length, 20634);
    for (final row in rows) {
      final v = row[0] as Map;
      final expected = row[1] as Map;
      final a = PanoramicCalculation(
          altitudeFt: (expected['altitudeFt'] as num).toDouble(),
          view: v['view'] as String,
          photoWidthDeg: (v['photoWidthDeg'] as num? ?? 90).toDouble(),
          windowDistanceCm: (v['windowDistanceCm'] as num? ?? 35).toDouble());
      for (final entry in a.values.entries) {
        expect(
            entry.value, closeTo((expected[entry.key] as num).toDouble(), 1e-9),
            reason: '${expected['altitudeFt']} $v ${entry.key}');
      }
      final f = a.centreRangeMm;
      expect(a.dropBelowLevel(-100, f), a.dropBelowLevel(100, f));
      expect(a.dropBelowLevel(100, f), closeTo(a.edgeDropMm, 1e-10));
      expect(a.riseMm, closeTo(a.edgeDropMm - a.centreDropMm, 1e-10));
    }
  });
}
