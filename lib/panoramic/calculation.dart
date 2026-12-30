import 'dart:math' as math;
import '../core/constants.dart';
import '../core/calculations.dart';

/// Exact sea-level tangency geometry. Independent of the other tool's settings.
class PanoramicCalculation {
  PanoramicCalculation(
      {this.altitudeFt = 35000,
      this.view = 'photo',
      this.photoWidthDeg = 90,
      this.windowDistanceCm = 35}) {
    if (!altitudeFt.isFinite || altitudeFt < 0 || altitudeFt > 100000) {
      throw RangeError('Use a finite altitude between 0 and 100,000 feet.');
    }
    if (!['photo', 'cabin', 'pilot'].contains(view)) {
      throw RangeError('Choose cabin, pilot or photo.');
    }
    if (view == 'cabin' &&
        (!windowDistanceCm.isFinite || windowDistanceCm <= 0)) {
      throw RangeError('Use a positive finite window distance in cm.');
    }
    if (!fieldDeg.isFinite || fieldDeg <= 0 || fieldDeg >= 180) {
      throw RangeError(
          'Use a field of view strictly between 0 and 180 degrees.');
    }
  }

  final double altitudeFt, photoWidthDeg, windowDistanceCm;
  final String view;
  double get radiusKm => AppConstants.earthRadius;
  double get altitudeKm => altitudeFt * 0.3048 / 1000;
  double get distanceKm => math.sqrt(altitudeKm * (2 * radiusKm + altitudeKm));
  double get slope => distanceKm / radiusKm;
  // Reuse the host's exact geometric dip throughout the UI range. The
  // equivalent atan expression avoids acos cancellation near sea level.
  double get dipDeg => altitudeFt < 1
      ? math.atan(slope) * 180 / math.pi
      : EarthCurveCalculator.calculateGeometricDip(altitudeFt * 0.3048);
  double get fieldDeg => view == 'cabin'
      ? 2 * math.atan(12.5 / windowDistanceCm) * 180 / math.pi
      : view == 'pilot'
          ? 90
          : photoWidthDeg;
  double get circleDiameterKm =>
      2 * radiusKm * distanceKm / (radiusKm + altitudeKm);
  double get insideFraction => altitudeKm / (radiusKm + altitudeKm);
  double get hiddenFraction => radiusKm / (radiusKm + altitudeKm);
  double get riseFraction => 0.5 * slope * math.tan(fieldDeg * math.pi / 720);
  double get riseMm => 200 * riseFraction;
  double get centreRangeMm => 100 / math.tan(fieldDeg * math.pi / 360);
  double get edgeRangeMm => math.sqrt(centreRangeMm * centreRangeMm + 10000);
  double get centreDropMm => dropBelowLevel(0, centreRangeMm);
  double get edgeDropMm => dropBelowLevel(100, centreRangeMm);
  double dropBelowLevel(double x, double f) => slope * math.sqrt(f * f + x * x);
  Map<String, double> get values => {
        'altitudeKm': altitudeKm,
        'radiusKm': radiusKm,
        'distanceKm': distanceKm,
        'slope': slope,
        'dipDeg': dipDeg,
        'fieldDeg': fieldDeg,
        'circleDiameterKm': circleDiameterKm,
        'insideFraction': insideFraction,
        'hiddenFraction': hiddenFraction,
        'riseFraction': riseFraction,
        'riseMm': riseMm,
        'chordMm': 200,
        'centreRangeMm': centreRangeMm,
        'edgeRangeMm': edgeRangeMm,
        'centreDropMm': centreDropMm,
        'edgeDropMm': edgeDropMm,
      };
}
