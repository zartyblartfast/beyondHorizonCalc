/**
 * BeyondHorizonCalc • Panoramic horizon
 * A spherical sea surface and straight rays. The view is level and rectilinear.
 * This predicts the geometric shape on a flat image. Perception varies.
 * The interface uses 10,000 to 100,000 ft in steps of 500 ft. The geometry
 * function also accepts lower heights so the sea-level limit can be tested.
 *
 * In a browser, load this file as a classic script and call panoramicHorizon().
 * In Node.js, run "node Horizon-calculations.js" for the three examples.
 * All returned values retain full floating-point precision.
 */
function panoramicHorizon({
  altitudeFt = 35000,
  view = 'photo',
  photoWidthDeg = 90,
  windowDistanceCm = 35
} = {}) {
  const R = 6371;                // Spherical Earth radius, km
  const radians = Math.PI / 180; // Radians per degree
  const windowWidthCm = 25;     // Illustrative passenger window
  const chordMm = 200;          // A 20 cm straight line in the example picture

  if (!Number.isFinite(altitudeFt) || altitudeFt < 0 || altitudeFt > 100000) {
    throw new RangeError('Use a finite altitude between 0 and 100,000 feet.');
  }

  // The line of sight is tangent to the sphere at the horizon.
  // Pythagoras gives d² = (R + h)² - R² = h(2R + h).
  const h = altitudeFt * 0.0003048;
  const d = Math.sqrt(h * (2 * R + h));
  const slope = d / R;
  const dipDeg = Math.atan(slope) / radians;

  // The horizon circle radius is R sin(dip).
  // The cap inside the circle covers 1 - cos(dip) of the facing hemisphere.
  const circleDiameterKm = 2 * R * d / (R + h);
  const insideFraction = h / (R + h);
  const hiddenFraction = R / (R + h);

  let fieldDeg;
  if (view === 'cabin') {
    if (!Number.isFinite(windowDistanceCm) || windowDistanceCm <= 0) {
      throw new RangeError('Use a positive window distance in cm.');
    }
    fieldDeg = 2 * Math.atan(windowWidthCm / (2 * windowDistanceCm)) / radians;
  } else if (view === 'pilot') {
    fieldDeg = 90; // Illustrative full span, including the window posts
  } else if (view === 'photo') {
    fieldDeg = photoWidthDeg;
  } else {
    throw new RangeError('Choose cabin, pilot or photo.');
  }
  if (!Number.isFinite(fieldDeg) || fieldDeg <= 0 || fieldDeg >= 180) {
    throw new RangeError('Use a horizontal field of view between 0 and 180 degrees, excluding both endpoints.');
  }

  // In a level flat image, x is the horizontal offset from the centre.
  // The eye is f units in front of the image. Use matching units for x and f.
  function dropBelowLevel(x, f) {
    return slope * Math.hypot(f, x);
  }

  // Scale the picture so the chord joining the horizon endpoints is 200 mm.
  const half = chordMm / 2;
  const centreRangeMm = half / Math.tan(fieldDeg * radians / 2);
  const edgeRangeMm = Math.hypot(centreRangeMm, half);
  const centreDropMm = dropBelowLevel(0, centreRangeMm);
  const edgeDropMm = dropBelowLevel(half, centreRangeMm);
  // The equivalent difference of the two drops is computed using the
  // half-angle identity to avoid subtracting nearly equal numbers.
  const riseFraction = 0.5 * slope * Math.tan(fieldDeg * radians / 4);
  const riseMm = chordMm * riseFraction;

  return {
    altitudeFt, view, fieldDeg, radiusKm: R, altitudeKm: h,
    distanceKm: d, slope, dipDeg, circleDiameterKm,
    insideFraction, hiddenFraction, chordMm, centreRangeMm, edgeRangeMm,
    centreDropMm, edgeDropMm, riseFraction, riseMm, dropBelowLevel
  };
}

if (typeof module !== 'undefined' && module.exports) {
  module.exports = { panoramicHorizon };
  if (typeof require !== 'undefined' && require.main === module) {
    console.table(['cabin', 'pilot', 'photo'].map(view => {
      const result = panoramicHorizon({ view, altitudeFt: 35000 });
      const { fieldDeg, distanceKm, dipDeg, riseMm } = result;
      return { view, fieldDeg, distanceKm, dipDeg, riseMm };
    }));
  }
}
