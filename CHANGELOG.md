# Changelog

## 25.0.0: Arena and courier polish · 2026-12-13

**[Public 25.0.0 release](https://github.com/TahashiburRahman/viewbreak-game/releases/tag/v25.0.0).** Signed ARM64 APK and Windows x64 ZIP are available on GitHub Releases.

### Changed

- Refined Cinder Clinic's shelter roofs and the relay markers across the arenas.
- Added subtle rim lighting to all ten couriers without adding meshes or draw passes.
- Improved loading text, short-screen Settings, and the optional Dash and Shield timer readouts.
- Embedded current screenshots and linked both playable builds from the README. No new gameplay rules or modes.

### Verified

- 75 smoke checks and 43,606 additional checks per final public package in Linux Godot. The GitHub asset digests match [the build checksums](docs/BUILD-SHA256SUMS.txt).
- Native Android/Windows launches and an on-device Android update remain untested.

### Source-only follow-up

- Grouped the game scene and scripts by responsibility; preserved 17 Godot script IDs and updated fixtures and resource paths.
- Fixed a shoulder-camera edge case where a locked target could be hidden behind cover. The view briefly falls back to first person when needed, without changing the selected camera or aim lock.
- The version name stays 25.0.0. The original tag and binaries are preserved.

## 24.0.0 · Loading readability and settings layout

- Larger loading typography and a deeper text gradient, pinned Done with a scrolling body on tight landscapes, optional 30 FPS touch presentation, retained arena contrast and tide-gauge detail. Reverse Recall was excluded.

## 23.0.0 · Arena contrast and HUD polish

- Wider Floodline tide gauges and Signal Fault relay diamonds, retained Falling Signal peaks and Clinic brackets, larger optional HUD text, fewer optional impact sparks, corrected short-screen Done placement. The recovered Precision Sweep prototype was removed to retain v22 gameplay.

## 22.0.0 · endurance cycle 20 (Android build 220000)

- Add an unranked No Guide retry for Original and Reverse Relay Sprint. The HUD direction aid is removed; in-world relays and run timing remain. Daily, best times and ghost traces are untouched.
- Add a controls reference inside Pause, with explicit return and desktop H access.
- Add a Relay chime toggle, on by default and limited to successful circuit links.
- Improve Signal Fault guardian silhouette with an opaque lavender edge pass on the existing material; no new meshes or draw calls in the matched Linux render.
- Expand built-in smoke from 71 to 75 checks for rapid, live, per-sector camera transitions.

## 21.0.0 · endurance cycle 19 (Android build 210000)

- Relay Drill can cycle through four distinct sector boards as well as the original starter. Replay keeps the chosen board; live match selection is untouched.
- Bold relay is an optional high-contrast HUD indicator with a white arrow on black and amber outline.
- Brief readiness sounds cuts only Dash and Shield ready-cue duration in half. Existing cues and defaults are unchanged.
- Unreadable Sprint record files are no longer replaced as if they were empty. Other records still work; repair or restore the affected file before new PBs can be stored.
- Wider Cinder Clinic relay brackets make sockets easier to spot at street level without changing routes, colliders or draw batches.

## 20.0.0 · endurance cycle 18 (Android build 200000)

- Surge gains the Skimmer: every fourth regular arrival is a quicker, one-hit variant with a longer readable warning. It does not replace bosses or alter Standard, Scout or Sprint.
- Recent runs → Sprint times shows local Original and Reverse times and earned medals for all four arenas without writing records.
- Optional ability-ready sounds announce Dash or Shield cooldown completion and respect the existing audio settings. Default is off.
- Immediate controller disconnect protection now also covers Ghost retry, ordinary retries, Restart and rematch launches. Distinct east/west markings are visible from both camera views.

## 19.0.0 · endurance cycle 17 (Android build 190000)

- Optional Retry with ghost replays a bounded trace of the previous Sprint on that exact route. The pink diamond is session-only and never collides or steers.
- Saved Gentle, Default and Fast gamepad look options act independently of mouse and touch; Default retains existing response.
- Signal Sweep compares catches against the prior completed round at the same pace within the practice session.
- Fixed small analog movements dashing in the previous direction. The Falling Signal skyline now has a clearer ringed-planet focal point.

## 18.0.0 · endurance cycle 16 (Android build 180000)

- A Sprint retry compares relay splits against the previous attempt on the same route, including Daily Sprint. Comparison is session-only; personal-best files are unchanged.
- In desktop overhead, G places or clears a cyan personal waypoint at the cursor. It does not steer the survivor, hides in combat and clears on arrival or the end of a run.
- Saved Large notices option increases notice text and adds contrast without moving the other HUD controls.
- Signal Memory controller focus starts on anchor 01 at Recall, not on Back. All four south landmarks have added original scene details.

## 17.0.0 · endurance cycle 15 (Android build 170000)

- Daily Sprint picks a local sector and route direction from the UTC date. The eight-day rotation covers all four sectors in both directions; retry retains the displayed pair and uses the existing local route best.
- Optional Relay compass adds a north-up overhead bearing alongside distance. Default display is unchanged.
- A distinct original Pulse sound warns once when the violet tell begins, using the existing sound settings.
- Background controller inputs can no longer resume an inactive run; Floodline has different east/west ferry-hall silhouettes.

## 16.0.0 · endurance cycle 14 (Android build 160000)

- Every third Endless circuit features the Pulse interceptor, with a violet warning and alternating short and long beats. Standard Mission and other circuits retain their normal cadence.
- Saved Tight, Default and Wide radial dead zones for gamepads. Default remains 22%.
- Optional timed rematch: win or extract within 120 seconds of active play. The goal changes no points, and missing it does not end the run.
- When a Signal Sweep round expires, controller focus moves from a disabled port to Replay. Distinct arena edge markings are visible in either view.

## 15.0.0 · endurance cycle 13 (Android build 150000)

- Reverse Relay Sprint sends players through relays 3 → 2 → 1 on the same 30-second course with separate local personal bests. Original Sprint is unchanged.
- On desktop, F interacts or fires and Space uses Dash or Shield in the appropriate view. A held key from an old input context does not trigger the new action.
- Endless Field charge now offers a choice: cooldown recovery or up to 8 HP, once after a circuit.
- After the third relay, returning overhead correctly guides the player to the interceptor. Each sector has distinct original pennants.

## 14.0.0 · endurance cycle 12 (Android build 140000)

- After an Endless circuit, an optional Field charge can shave up to two seconds off each running Dash and Shield cooldown. It never consumes a charge when both are ready.
- Optional rematch goals now show live progress without covering critical notices.
- Signal Sweep offers Steady, Standard and Quick practice; Standard keeps its original pace.
- Holding a touch action across a view change no longer unexpectedly triggers the new action when released. More cover edges and closed clinic entrances read correctly at a glance.

## 13.0.0 · endurance cycle 11 (Android build 130000)

- Added Signal Sweep in Field controls: catch a roaming signal during a 20-second practice round, with streak and accuracy feedback and no saved scores.
- Touch action buttons have saved 100%, 85% and 70% idle-fill intensity options; text, feedback and outlines stay opaque.
- Added 1–4 and R shortcuts in Signal Memory for anchors and show/replay.
- A run reliably pauses if the controller disconnects immediately after resuming, even before the first stick input. Refined each sector’s distant landmark silhouette.

## 12.0.0 · endurance cycle 10 (Android build 120000)

- Relay Sprint shows cumulative splits and individual legs, including partial timing on timeout. Personal-best format is unchanged.
- Desktop Q toggles combat view without changing the right-mouse hold flow or the controller switch. HUD identifies the active control.
- Signal Memory offers Slow, Normal and Fast playback while retaining the same recall sequence and focus behavior.
- Fast mouse or touch swipes now count when crossing the actual target ring in Relay Drill. New static inlays identify all relay sites.

## 11.0.0 · endurance cycle 9 (Android build 110000)

- Relay Sprint saves a separate personal best per sector and awards Bronze, Silver or Gold for successful times. No ranked scores or Recent runs entries are affected.
- Added overhead WASD movement with directional dash and safe keyboard, mouse, touch and controller handoff.
- Added optional Aqua and Lime high-contrast reticle palettes for all three sight shapes. Classic remains unchanged by default.
- Dash now shows the brief return-to-overhead lock before it is eligible. Removed decorative healing-like markings from solid roofs and improved cover edges.

## 10.0.0 · endurance cycle 8 (Android build 100000)

- Added Relay Sprint, an unranked race to link three real relays in 30 seconds without enemies. Available beside Deploy; normal Mission and Endless are unchanged.
- Added saved Compact, Default and Large touch action targets, including left-handed layouts. The Default target dimensions are unchanged.
- Recent runs can filter by result and sector without editing saved runs or ranked scores.
- Signal Memory freezes playback while the app is interrupted, so resuming does not skip a clue. All four arenas have updated landmark silhouettes.

## 9.0.0 · endurance cycle 7 (Android build 90000)

- Controller menus now support D-pad focus, A to select and B to go back. Mouse and touch still work.
- Field controls now includes Signal Memory: watch, replay and recall five numbered-anchor sequences. Drills do not change live records.
- Added saved Soft / Normal / Strong cue volume and Short / Long signal length with audible preview unless muted. Legacy defaults are unchanged.
- In-progress dashes freeze rather than disappear when interrupted. Updated distinct skies without changing walk routes or collision.

## 8.0.0 · endurance cycle 6 (Android build 80000)

- Added optional in-match gamepad controls. Move or look on sticks, switch views with LB, fire or interact with RB, and use the south button for Dash or Shield. Start pauses; menus still use mouse or touch.
- Added Recent runs on the title screen. The last eight results are saved locally and separately from best scores.
- Added four original synthesized sound cues for relay, damage, healing and clear, with a saved mute option.
- Refined route markers and distinct skyline landmarks. Endless results report total relays instead of the current circuit’s reset counter.

## 7.0.0 · endurance cycle 5 (Android build 70000)

- Try optional rematch goals after a run: link two relays, score three takedowns, or beat the last score without a bonus or a rule change.
- Save a Direct, Steady or Sweep camera response and independent Invert Y for desktop mouse or touch. Direct remains the default.
- At low health, find the closest usable med station or see when one reopens. Relay distance appears in the objective line. Med-station signs visibly switch from plus to minus while recharging.
- Enemy arrivals avoid occupied corners when another valid site is available. The selection now uses the run’s own random generator.

## 6.0.0 · endurance cycle 4 (Android build 60000)

- Added a replayable Relay Drill from the survivor picker. Link three relays, switch view, and clear a target without changing a live run or score.
- Added persistent Etched, Bold and Ring reticles plus Reduced Motion, with live settings previews.
- A pause or focus loss during deployment now requires an explicit Resume. Leaving desktop combat view also restores the appropriate overhead hint.
- Sharpened sector landmarks and shared cue resources across actors without changing collisions or gameplay timing.
- Kept developer-only test and capture code out of both platform exports.

## 5.0.0 · endurance cycle 3 (Android build 50000)

- Added Endless circuits as a separate playable format while Mission remains the default. Relays alternate order, interceptors scale with a cap, and each completed circuit returns up to 8 HP.
- Added optional extraction through Pause after the first circuit, independent Endless records per difficulty, and a debrief that reports cleared circuits.
- Hardened settings startup against malformed values and non-finite numbers; valid settings remain intact.
- Added route-side reflector details in all four arenas and raised the Falling Signal satellite for better visibility.
- Added a long-session restart and lifecycle fixture plus mode and extraction coverage.

## 4.0.0 · endurance cycle 2 (Android build 40000)

- Added Scout and Surge difficulty to the sector picker, with independent records and Standard-only rank thresholds.
- Added an after-action breakdown and direct sector redeploy, preserving the chosen loadout.
- Fixed retained textures from burst input in live picker previews and made malformed local score values safe.
- Improved arena landmark readability without changing collisions.

## 3.0.0 · endurance cycle 1 (Android build 30000)

- Added offline Daily dispatch, Practice weakest, and sector best/next-rank display.
- Added readable Shield uptime/recharge, Dash and chain timing, with better offscreen relay markers.
- Layered new original material details into all four arenas without adding collision.
- Fixed same-tick defeat being overwritten, defeat clock drift, touch move speed exceeding Dash, and bots revisiting passed waypoints.
- Expanded smoke, picker, HUD, outcome, movement and high-density scene reload coverage.

## 2.1.0 · development review (Android build 20101)

- Reworked all ten survivors and all four enemy models for clearer play-scale silhouettes and back views. Added contact shadows in all four arenas.
- Corrected the third-person aiming pose and widened the framing so the player clears the reticle. Near-target fallback is held briefly to avoid camera flipping; physical-cover fallback remains immediate. Separate **Close View** and **Cover** labels explain the reason.
- Added an overhead contrast cue for the Signal Fault guardian.
- Added visible fire recoil and Shield bracing to both combat views. First person has an etched sight; third person uses a small aim marker. No changes to shot timing, firing origin, damage, or shield duration.
- Built matching Android APK and standalone Windows EXE. Added fresh screenshots, two gameplay clips and a repeatable QA workflow.

## 2.0.0 · previous development checkpoint

- Rebuilt Floodline, Falling Signal, Cinder Clinic and Signal Fault with distinct routes and threats.
- Added persistent first- or third-person combat selection, dispatch objectives, and touch controls.

The earlier 2.0 and 2.1 review packages were not published as GitHub releases.
