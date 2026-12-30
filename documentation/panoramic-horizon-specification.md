# Panoramic Horizon

**BeyondHorizonCalc.com · Implementation brief for Hermes Agent · 21 December 2026**

## What to build

Add **Panoramic Horizon** as a second calculator on BeyondHorizonCalc.com. The existing calculator asks how much of a distant object Earth hides. This one asks how much the horizon arches across the observer’s view. Preserve the existing calculator, examples, links and results. Follow the site’s current navigation, style and accessibility conventions.

## Agreed site integration and Human-First UI

Keep the established site name **Beyond Horizon Calculator** and domain **beyondhorizoncalc.com**. Separate the shared site identity from the purpose of each tool. Do not rebrand the site or introduce a separate landing page.

### Shared banner and tool navigation

The shared banner remains visible in both views and uses this exact copy:

**Beyond Horizon Calculator**

> Explore how Earth’s curvature shapes what you can see.

Immediately beneath the banner, provide one compact, clearly labelled tab-style navigation control, in this order:

**Beyond the horizon** | **Panoramic horizon**

Show only the selected tool's content. The root URL opens **Beyond the horizon**, retaining the existing calculator as the familiar default. Give each tool a directly shareable address and support browser Back and Forward. `/panoramic-horizon/` is a proposed route, not a committed implementation choice; resolve routing against the host application's deployment setup before implementation. Preserve existing links and shared results.

Switching tools must preserve each tool's current inputs and selections during the session. Keep their calculation state independent: altitude, presets and refraction settings must not silently propagate between tools. Cross-reload persistence is not a new requirement.

### Tool-specific descriptions

Place one short contextual description below the navigation for the selected tool. Replace the old functionality-specific shared banner description with this tool-specific copy rather than displaying it above both tools.

For **Beyond the horizon**:

> Calculate how much of a distant object is hidden by Earth’s curvature.

For **Panoramic horizon**:

> Explore why horizontal curvature is hard to see, even from an airliner. Change your altitude and field of view to compare the views.

Use **Panoramic Horizon** as the feature name, but do not add another large visible heading repeating the selected tab. Retain a meaningful accessible heading structure. The exact navigation label is **Panoramic horizon**.

### Clean interaction hierarchy

- Keep one shared title, one top-level navigation row and one contextual description. Do not add a sidebar, hamburger menu, dashboard, introductory choice cards, promotional badges, onboarding tour or automatic explanation popup.
- Preserve the existing **How it works** link. Do not expand the header into competing educational links.
- Keep the **Cabin window / Cockpit / Wide-angle photograph** selector visually subordinate to the top-level tool navigation and close to the observer illustration it controls.
- Keep calculations and supporting educational detail optional and collapsed initially. Preserve keyboard access, visible focus, an unambiguous selected state and readable labels on narrow screens. Choose accessible link/tab semantics appropriate to the implemented routing.
- Preserve the original calculator's examples, inputs, outputs and behaviour; integration must not redesign that tool unnecessarily.

### Reference package status

This revised specification governs the integrated site. The supplied HTML, workbook, JavaScript and ZIP remain the original reference package, not an updated implementation of the site navigation or copy. In particular, the standalone HTML still has its own large feature heading and the following legacy introduction:

> Why is horizontal curvature so hard to see when you look out to sea? Change your altitude and field of view to see how much the horizon arches from left to right.

That legacy introduction is retained here solely to document the reference and keep its existing static verification meaningful. Do not use it instead of the agreed integrated-site copy above. Passing the supplied test does not verify the new navigation or banner requirements; add host integration checks for those separately. Updating documentation does not authorize implementation or deployment.

### Changes for this handover

- Raise the maximum to **100,000 ft** (30.48 km) so a user can explore high-altitude balloon views. Keep the default at 35,000 ft, the minimum at 10,000 ft and the step at 500 ft.
- Remove the Isle of Man from the map selector. Use **London** as the replacement default and as the fallback for stale or unknown selections. Keep the other eight choices.
- Use the exact phrase **horizontal curvature** in the visible tool description, with the agreed airliner-focused wording above.

## Files and implementation order

Extract the package into one directory. Open `Panoramic-Horizon.html` in a modern browser to try the reference design. It loads `Horizon-calculations.js` from the same directory. The geography is embedded. No location permission, build step or map service is needed.

1. Inspect the host project and add the section using its own components. Keep the existing calculator’s settings independent. The supplied page is a working design reference.
2. Use the supplied calculation function, or port it and check the results against it. Reuse existing host calculation-engine constants, unit conversions and exact geometry where their units and assumptions match; do not duplicate compatible primitives or import the original tool's refraction settings. Distinguish exact spherical formulas from short-height approximations and tangent sightline distances from surface distances. Bind the figures, globe, horizon trace and worked examples to the same inputs.
3. Add the viewing controls, information panel and calculation downloads. Preserve the three views at every altitude. Wide-angle photograph can illustrate the balloon case without an extra tab.
4. Run `node check-horizon.cjs` in this folder, then test the integrated page against the acceptance checks below. Report changes and any differences from the reference. Deployment is a separate decision.

## Screen and behaviour

### 1. Your altitude

Provide a labelled slider with the selected value in feet, thousands separators, endpoint labels and keyboard support. Update both diagrams and all open calculations as the user moves it. The slider has 181 positions, including 35,000, 40,000 and 100,000 ft. Treat altitude as the height of the eye or camera above mean sea level.

### 2. The full panoramic horizon

Keep both maps above the viewing controls. Show a globe centred on the selected location, with a gold circle drawn to scale and a **10×** enlargement alongside it. Mark the observer’s position in the enlargement. Keep the entire circle visible at the maximum altitude, including on a phone.

The agreed educational sequence is **altitude-responsive globe and horizon footprint first, observer views second, optional measuring guides third**. The globe establishes how small the visible surface region remains relative to Earth at aircraft altitudes; the subtle window-view arch reinforces that context. Do not move the observer illustration ahead of the globe or exaggerate its curvature for visual impact. Retain the 100,000 ft maximum; an orbital-style cone illustration is not an additional required interactive view.

Make the main result **“99.83% of the surface on this half of Earth lies beyond your horizon.”** Substitute the calculated percentage. Show **Surface within your horizon** and **Distance across the horizon circle** beneath it.

- **Map centred on** offers Auckland, Buenos Aires, Cairo, London, New York, Singapore, Sydney, Tokyo and Vancouver. London is selected on first use.
- Use the hint “Choose a familiar place to judge the scale.” Moving the map changes only the geographic backdrop. Preserve the altitude, field of view, guides and calculated figures.
- Use this map paragraph: “The gold circle marks the horizon in every direction for an observer above its centre, at the selected altitude. It shows how far they could see across a smooth sea. Mountains beyond the circle may still rise into view.”
- Keep **10× enlargement**, without the linear-magnification explanation. Put the complete attribution in a small, initially collapsed **Map sources** section near the map: “Orthographic maps: Natural Earth coastlines (1:10m) via QGIS; IANA city coordinates.”

### 3. Your view of the horizon

| View label | Control | Behaviour |
|---|---|---|
| Cabin window | Distance from your eyes to the window | 12.5 to 60 cm in 0.5 cm steps, initially 35 cm. Model a 25 cm wide opening with the eye opposite its centre. Display the derived horizontal field of view. |
| Cockpit | Fixed illustrative view | Span 90° across the complete windscreen. Show posts interrupting the view. Measure the full span across them. |
| Wide-angle photograph | Width of view | Initially selected. Allow 40° to 120° in 5° steps, initially 90°. Use a level, ideal rectilinear view. |

Use **Width of view** for the main viewing labels (technical calculation labels may remain). Explain: “The angle from the left edge of the view to the right. A larger angle shows more of the horizon.” Use **Distance from your eyes to the window** in both the cabin control and its accessible name.

Cabin copy: “This example uses a window 25 cm wide, with your eyes facing its centre. Move closer to see more of the horizon.” Cockpit copy: “This example shows a 90° view across the windscreen. The window posts block parts of the horizon.” Keep the photograph sentence unchanged: “Simulated with a level camera and no lens distortion.”

Preserve each view’s settings when switching. Keep the scene illustrative and the curve to scale. A wider view can reveal a greater arch. The model makes no guarantee about what any particular observer will notice.

Keep the **ⓘ** beside **Wide-angle photograph** as a separate button. Open on hover, click, tap or keyboard activation. Clicking can keep the information open. Allow Escape, close and outside click to dismiss it without changing the view. Show a straight grid beside the same grid projected through a fisheye lens. Use this wording.

> **Is this a fisheye view?**
>
> No. This simulation has no lens distortion. Straight lines stay straight, even at the edges.

### 4. Results and guides

- Keep **Distance to the horizon** and **Angle below eye level** visible. Use: “The distance is measured straight from your eyes to the horizon. The angle tells you how far below eye level the horizon sits.”
- **Show eye level** adds a labelled dashed horizontal line.
- **Compare with a straight line** joins the two visible endpoints with a red line, marks the horizon centre and reveals **How much does the horizon curve?** Use: “Imagine printing this view so the red line is 20 cm long. The horizon would rise [riseMm] mm above it at the centre.” Substitute the dynamic rise to two decimal places and keep the value conspicuous. Do not show a sagitta percentage, jargon, “just”, or a screen-size disclaimer here; keep the percentage and technical terminology in optional calculations. Accessible observer descriptions refer to the red line, not a chord.
- Both guides start off and work independently. Round main distances to whole kilometres, angles and percentages to two decimals, and the example rise to two decimal places in millimetres. Show the cabin field of view to one decimal place.

### 5. Show calculations

Keep this section collapsed initially. Show the actual inputs, units, assumptions, formula, substituted values and result for each output. Update the figures in place. Include **How is the curve drawn?**, **Horizon circle and area on the globe** and **View calculation code**. Provide the readable source and `Horizon-calculations.xlsx` for download. Label the download **Download spreadsheet (.xlsx)**. Explain: “The spreadsheet starts at 35,000 ft. Change cells C6 to C8 to try another altitude or view.” Before the curve equations, define: “The straight line joining the two ends is called the chord. The gap between that line and the horizon at the centre is called the sagitta.” Keep technical equations intact.

Main assumptions copy: “These calculations use a spherical Earth with a radius of 6,371 km and a smooth sea surface. They leave out mountains and the bending of light through the atmosphere.” Use a spherical Earth with radius **6,371 km**, straight light rays, a smooth sea surface, no terrain and no atmospheric refraction. Keep this model independent of any refraction factor selected in the existing calculator. The same radius must appear in the calculations, workbook, diagram labels and source.

## Geometry for implementation

Retain full precision until display. In the equations below trigonometric functions use radians. Convert angles to degrees for the interface.

| Quantity | Calculation |
|---|---|
| Altitude in kilometres | `h = altitudeFt × 0.0003048` |
| Line-of-sight distance in kilometres | `d = sqrt(h × (2R + h))` |
| Horizon dip | `δ = atan(d / R)` |
| Diameter of the horizon circle in kilometres | `D = 2R × d / (R + h)` |
| Fractions inside and beyond the horizon | `h / (R + h)` and `R / (R + h)`. Multiply each by 100 for percentages. |
| Gold radius on the globe | `globeRadiusPx × D / (2R)`. Multiply by 10 in the enlargement. |
| Cabin field of view | `F = 2 × atan(12.5 / distanceFromWindowCm)` |
| Rise divided by chord length | `s = 0.5 × (d / R) × tan(F / 4)` |
| Rise on the reference picture | `200 × s` millimetres |

For a visible span of width `W`, the focal length in the same units is `f = (W/2) / tan(F/2)`. Use the actual clear opening for the cabin span. At horizontal offset `x` from the centre, draw the horizon at `y = eyeLevelY + (d/R) × sqrt(f² + x²)` with positive y downwards. Use the same horizontal and vertical scale. The drop at either endpoint minus the drop at the centre equals the sagitta. The equal dip angle all around the observer is consistent with a curved trace on a flat picture.

## Acceptance checks

The following results use the 90° photograph and a 200 mm chord. Extra digits are included for verification.

| Altitude (ft) | Distance (km) | Dip (°) | Diameter (km) | Beyond the horizon (%) | Centre rise (mm) |
|---:|---:|---:|---:|---:|---:|
| 10,000 | 197.096 | 1.7720 | 394.004 | 99.9522 | 1.2814 |
| 35,000 | 368.843 | 3.3134 | 736.454 | 99.8328 | 2.3981 |
| 40,000 | 394.334 | 3.5418 | 787.161 | 99.8090 | 2.5638 |
| 100,000 | 623.943 | 5.5934 | 1,241.945 | 99.5239 | 4.0566 |

- Confirm the shared **Beyond Horizon Calculator** banner, exact shared description, both exact navigation labels and the selected tool's exact contextual description. Confirm there is no duplicated large feature heading or original-tool description above the panoramic tool.
- Confirm the root URL defaults to **Beyond the horizon**, each tool is directly addressable, refresh preserves the addressed tool, and browser Back/Forward selects the correct tool. Verify existing links and shared results still work.
- Change inputs in each tool, switch away and back, and confirm preservation without cross-tool setting changes. Check keyboard operation, selected state, focus visibility and narrow-screen navigation without adding a hamburger menu.
- Confirm the globe-first educational sequence, subordinate observer-view selector, nine map choices and London default. Confirm every altitude step works and 100,500 ft cannot be selected.
- At 35,000 ft, the default cabin view gives 39.3° and a 1.00 mm rise. The cockpit and 90° photograph both give 2.40 mm. Their horizon distance and dip are identical.
- At 100,000 ft the default photograph gives **624 km**, **5.59°** and **4.06 mm**. Check that the circle, guides and curve fit without clipping. Verify the reference workbook reproduces the figures.
- Exercise the layout at 320 px, tablet and desktop widths. Check text wrapping, light and dark themes, labels, touch, keyboard use, the lens panel and both downloads. Confirm that the original calculator still works.
- The supplied test checks all 20,634 altitude and view combinations against alternative geometric expressions. It also checks the reference page’s controls, map data and file links. Run the host project’s own tests after integration.

## Scientific context and scope

Explain the physical geometry before optional projection details using these two paragraphs:

> The horizon forms a circle around you on Earth’s surface. You are above the plane of that circle, looking slightly down towards it. Across the view ahead, its edge forms a shallow arch.

> The drawing uses your altitude and the width of your view to calculate that arch.

Do not attribute the physical curvature to unwrapping a cylinder. The sightlines form a cone, not a cylinder. A cylindrical panoramic projection is a different mapping: its constant-height horizon trace stays straight when unrolled and does not acquire drooping ends through unrolling. Keep this technical distinction out of the main introductory narrative; it must not suggest that Earth's horizon curvature is manufactured by image flattening. The existing rectilinear calculation model remains unchanged.

Retain two brief, optional explanations with the revised copy. Under **What did the researcher see at 35,000 ft?**, use: “David K. Lynch reported that, with a clear, unobstructed horizon, below about 60° he could not see the curve; at 90° or wider he could see a slight curve. What you can make out also depends on how clear the horizon is and your eyesight.” Under **How we notice a curve**, use: “We see fine detail best where we look directly, but we can also notice curves towards the edges of our vision.” Retain all citations. Attribute the field-of-view observations to [David K. Lynch, Applied Optics (2008)](https://doi.org/10.1364/AO.47.000H39). His observations at around 35,000 ft depend on visibility and field of view. Avoid a universal threshold. [Whitaker and colleagues, Vision Research (1993)](https://pubmed.ncbi.nlm.nih.gov/8273288/) provide background on detecting curves across the visual field. See also [horizon dip geometry](https://aty.sdsu.edu/explain/atmos_refr/dip.html) and [photographic projections](https://ptgui.com/man/projections.html).

The first release covers the calculator, the agreed views, these explanations and transparent mathematics. Leave stitched panoramas, photo uploads, field-data comparisons, prediction challenges, automatic location detection and additional trust features outside this handover.
