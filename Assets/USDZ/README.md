# Optional USDZ models

All shipped models are generated from primitives. To replace one, add a USDZ file here with the exact resource name below and ensure it is copied into the `OrbitOdyssey` app bundle.

| Resource | Replaces |
|---|---|
| `ship.usdz` | Player spacecraft |
| `ember.usdz` | Ember |
| `tides.usdz` | Tides |
| `verdant.usdz` | Verdant |
| `azure.usdz` | Azure |
| `frost.usdz` | Frost |

In XcodeGen, add files under a top-level `Assets/USDZ` entry in `project.yml` or use a folder reference. The loader uses `Bundle.main.url(forResource:withExtension:)` and falls back to the procedural model when no file exists. Keep models at meter scale; the planet loader does not override the radius of a USDZ.
