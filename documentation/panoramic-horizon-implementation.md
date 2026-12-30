# Panoramic Horizon: local implementation

This records the local Flutter implementation, not a deployment announcement.
The [governing specification](panoramic-horizon-specification.md) is copied from the supplied implementation brief, with the agreed observer-centred map wording. The original standalone HTML is a design/reference artifact, not the integrated app.

## Integration and routes

- `lib/main.dart` retains the shared site identity, guide and existing menu, and adds a compact two-tool navigation row.
- `lib/navigation/tool_router.dart` uses Flutter's default hash URL strategy: the site root (or `/#/`) selects **Beyond the horizon**; `/#/panoramic-horizon/` selects **Panoramic horizon**. For a subdirectory host, these fragments follow that host's application base path. A bare `/panoramic-horizon/` server path is not the implemented shareable URL and does not require a server rewrite.
- One stable page maintains both tools' independent session state. Hidden tools cannot receive focus; switching away dismisses the panoramic lens overlay. Reload selects the addressed tool but does not persist edited inputs.
- `lib/panoramic/` provides native Flutter controls, globe-first maps, three observer views, optional guides, calculations, references and downloads. There is no additional standalone horizon/cone diagram or `horizon-diagram-preview.html` in this feature.
- The original calculator's calculation engine is unchanged. Panoramic geometry reuses its 6,371 km radius and exact geometric dip, without using the original calculator's refraction settings.

## Reference assets and verification

`assets/panoramic/` includes the supplied JavaScript and workbook, plus nine unchanged embedded orthographic map projections extracted from the supplied HTML. These are bundled assets, not a map service; there is no geolocation request. Map attribution is available in the initially collapsed **Map sources** section.

Run from the repository root:

```sh
flutter test
flutter analyze lib/main.dart lib/navigation lib/panoramic lib/widgets/dialogs/report_dialog.dart lib/widgets/dialogs/report_download_stub.dart lib/widgets/dialogs/report_download_web.dart test/panoramic test/widgets/navigation_shell_test.dart
flutter build web
python3 tool/verify_panoramic_workbook.py
```

The geometry test invokes Node.js against the **included** `assets/panoramic/Horizon-calculations.js` and compares all 20,634 supported combinations to the Dart port. Node.js must be on PATH. The source panel loads only when opened and displays an error if its bundled source is unavailable. Widget tests cover that failure path, exact copy, input ranges, per-view settings, map fallback, diagram scaling, guides, optional calculations, lens interactions, navigation, state retention and narrow layouts.

`tool/verify_panoramic_workbook.py` evaluates only an allowlisted AST formula subset from the bundled workbook and compares default formula results to its cached values. It also prints the four specification altitudes. It does not run Excel or LibreOffice and is not an application recalculation claim.

With the original reference package available, run `node check-horizon.cjs` in that package directory. To reproduce the atlas, run `node tool/import_panoramic_atlas.cjs path/to/Panoramic-Horizon.html` from the repository root. That command writes `assets/panoramic/atlas.json`; use the supplied trusted reference HTML.

## Release boundary

Building `build/web` is local verification only. This work does not run deployment scripts, publish build artifacts, or change hosting settings. The local checkout contains no `.github/workflows` files; the existing PowerShell deployment script describes a separate `gh-pages` publication. Read-only GitHub API checks during this review reported legacy Pages hosting from `gh-pages` at `/`, and only the dynamic `pages-build-deployment` workflow. No main-branch deployment workflow was found. Recheck hosting settings or external automation before a later push if deployment is not authorized. Do not infer production status from a local build.

The documentation is kept under `documentation/`, separate from the existing `docs/` web entry-point/deployment-support files. Browser downloads are web-only; the conditional non-web helpers report unsupported operations rather than pretending to save files.
