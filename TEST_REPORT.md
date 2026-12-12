# Viewbreak 2.0 development QA

Tested with Godot 4.7.2 against the integrated project and four replacement
sectors. These checks exercise the actual game scene and shared world; they are
not physical Android or a Windows-native interaction claim.

| Lane | Result |
| --- | --- |
| Desktop regression | 64 assertions passed: ten survivor choices, four sectors and their threats, deploy, movement, scope switch, aim, zoom, shield, score, defeat, restart, shared animation. |
| Dispatch checks | 56 assertions passed: all 12 relay cells both navigable and free of hard collision, scope cannot activate relays, interceptor state/damage, victory and reset checked across all four sectors. |
| Combat camera | 15 assertions passed: defaults, persistence/reload, pause, third-person avatar and reticle, shared shot ray, actual wall fallback and recovery. Use a fresh isolated Godot data directory for this test. |
| Synthetic touch, 1280×720 | 46 assertions passed: tap menus, drag/release/cancel, aim/fire, actions, scope and overhead state, Back/pause, three restarts, LOS and hazard. |
| Synthetic touch, 1600×720 | Same 46 touch assertions passed at 20:9. |
| Rendered Linux | Captures from the real Godot application using Mesa llvmpipe: title, illustrated loading, ten survivor picks, sector select, four overhead layouts and first-person scope. Scripted fixtures position the camera consistently. |

Reproduction commands are in the README. For the rendered lane, set
`VIEWBREAK_CAPTURE_DIR` to a writable output folder and run the actual game
with `godot --path . --script tools/capture.gd -- --touch-ui` on a working display.

Headless tests do not measure GPU frame pacing. Physical touchscreen feel,
real cutouts, launcher presentation and Windows/Android device behavior
must be reported separately from these source checks.
