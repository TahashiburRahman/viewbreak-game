# Viewbreak 2.1.0 development QA

Tested with Godot 4.7.2 against the integrated project and four replacement
sectors. These checks exercise the actual game scene and shared world; they are
not physical Android or a Windows-native interaction claim.

| Lane | Result |
| --- | --- |
| Desktop regression | 64 assertions passed: ten survivor choices, four sectors and their threats, deploy, movement, scope switch, aim, zoom, shield, score, defeat, restart, shared animation. |
| Dispatch checks | 56 assertions passed: all 12 relay cells both navigable and free of hard collision, scope cannot activate relays, interceptor state/damage, victory and reset checked across all four sectors. |
| Combat camera | 38 assertions passed: defaults, persistence/reload, pause, third-person avatar and reticle, shared shot ray, actual wall fallback and recovery, point-blank projection guard, clear 3 m and 6 m fixture envelopes, and forward aim/fire alignment for all ten survivors. Use a fresh isolated Godot data directory for this test. |
| Synthetic touch, 1280×720 | 46 assertions passed: tap menus, drag/release/cancel, aim/fire, actions, scope and overhead state, Back/pause, three restarts, LOS and hazard. |
| Synthetic touch, 1600×720 | Same 46 touch assertions passed at 20:9. |
| Close-camera stability | 258 assertions passed, including 240 actual near-threshold movement samples, immediate physical-cover fallback, projectiles retaining origin/velocity and the overhead-only guardian cue. See tests/camera_hysteresis_qa.gd. |
| Repeated live camera switches | 288 switches per layout across all four maps, 576 total: active threats, actual enemy damage, live-state identity, valid tap/shoot, swipe and cancel, physical cover fallback/recovery, pause/resume, defeat and touch restart. See tests/view_switch_stress.gd. |
| Combat presentation | 38 assertions passed in first and third person: stance and viewmodel recoil, stable camera/reticle, Shield brace/recovery, unchanged shot origin/speed/cooldown, unchanged Shield duration/recovery and damage rules, and reduced flashes. See tests/combat_pose_qa.gd. |
| Faction hit areas | 21 assertions passed: rays register at four visible cores, open gaps miss, cover blocks shots, and navigation footprints are preserved. |
| Map navigation | 112 route pairs passed across spawn, pickup and player cells, 28 per refreshed arena. |
| Live relay drive | All 12 relays reached using synthetic touch movement on the authored routes, not position teleporting. |
| Supplemental framing audit | Independent Godot projection check of all ten survivor meshes with all four sectors and live enemy collision. At 3.25 m, open shoulder view and target lock on all four; minimum separation was 32.3 pixels in the 1600×720 layout. At very close range the first-person fallback keeps the active reticle unobscured. |
| Rendered Linux | 17 captures from the real Godot application using Mesa llvmpipe at 1600×720 in touch layout: title, survivor selection, sector selection, combat camera settings, illustrated loading and all three views on all four arenas. Scripted fixtures position the opponents consistently. |

Reproduction commands are in the README. For the rendered lane, set
`VIEWBREAK_CAPTURE_DIR` to a writable output folder and run the actual game
with `godot --path . --script tools/capture.gd -- --touch-ui --astra-views` on a working display.

Run the dedicated switch stress lane with `godot --headless --fixed-fps 60 --path . --script tests/view_switch_stress.gd -- --touch-ui --wide`; omit `--wide` for 1280×720.

Headless tests do not measure GPU frame pacing. Physical touchscreen feel,
real cutouts, launcher presentation and Windows/Android device behavior
must be reported separately from these source checks.


## Exact export verification — 2.1.0 / 20101

- Both binaries were exported from one source snapshot. All ten compiled core scripts match across their embedded game data. All fourteen revised model imports match the source snapshot. The APK signature/alignment and the Windows x64 embedded game pack were verified.
- Packaged stress: Android standard and wide layouts, plus Windows in simulated touch layout, each passed 288 switches and 1,413 checks under live threat. The Windows pack also passed 192 synthetic mouse switches and 480 checks.
- Both packaged projects passed 258 close-camera checks, 38 shield/fire checks, 112 navigation paths and 12 touch-driven relay routes.
- Independent collision sweep on the unchanged four-map geometry reached 534/534 paths and escaped 486/486 deliberate contacts, including dash approaches, over 139,005 real physics ticks. No arena exits or permanent traps in those samples. This was a geometry-focused 20004 sweep, not a proof against every enemy combination.
- Independent 20101 audit: 1,200 threshold oscillations across four maps and 30/60/120 Hz timing; no camera flapping in those samples. The Shield cooldown label can still lose contrast against very bright scenery, a follow-up polish item.
- Native Android and Windows starts, sustained frame pacing and phone heat are unverified. Review APK and EXE are not public releases. See [checksums](docs/BUILD-SHA256SUMS.txt).
