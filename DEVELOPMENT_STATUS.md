# Viewbreak 25.0.0 development status

[Public v25 playtest downloads](https://github.com/TahashiburRahman/viewbreak-game/releases/tag/v25.0.0) are available for Android and Windows.

## Current scope

Subtle opaque rim on all ten courier models without extra meshes or passes, Clinic shelter roof vents, readable optional Dash and Shield timers. Anchor and Guard Drill were excluded.

Four arenas and ten survivors remain. Gameplay rules are unchanged from v22. Official device installation, native Windows play and physical-controller timing remain unverified. Avoid interpreting forced above-cap enemy tests as normal-device FPS. Next: native launch and Android save-retention checks.

## Cycle 20

Three new playable controls landed: No Guide practice, controls reference while paused, and an independent relay-link chime toggle. The current four sectors have explicit live world continuity smoke checks. Optional reload soak checks high bot counts, camera switching, and cleanup separately from graphics performance.

## Cycle 19

The optional sector boards stay isolated from real runs. Bold relay and Brief readiness are off by default. Malformed Sprint PB files are preserved and identified in the affected route's result; no auto-repair is attempted. Cinder Clinic sockets have wider brackets; collider and route signatures remain unchanged.

## Cycle 18

Surge has a quicker regular Skimmer variant, local Sprint times now have a consolidated read-only view, and optional readiness sounds respect current volume settings. Retry paths restore controller ownership with neutral axes.

## Cycle 17

Optional noncolliding Sprint trace, pad-specific look gain, session-only Sweep comparisons and corrected analog dash direction are integrated. Falling Signal’s planet clears the horizon without changing any route or collision.

## Cycle 16

Retry pace deltas are isolated by Sprint route, desktop G can mark a non-navigating personal target, and Large notices respects layout. Controller Recall focus now returns to an actual anchor instead of leaving the exercise.

## Cycle 15

Daily Sprint adds eight offline UTC route pairings; optional relay bearings and Pulse audio give usable visual/audible navigation cues. Background joypad events no longer resume active gameplay while either lifecycle state is inactive.

## Cycle 14

Endless Pulse variety, timed rematch, stored radial dead-zone choice, Sweep replay focus and four sector-specific edge patterns are integrated. Original default controls and unmodified Mission cadence remain intact.

## Cycle 13

Reverse Sprint has separate local sector bests. Desktop F and Space add action bindings; optional Endless recovery now offers a small patch-up instead of cooldowns. Deferred interceptor feedback no longer points to a nonexistent relay.

## Cycle 12

Endless offers a one-use Field charge after a circuit, rematch goals show a live meter, and Sweep offers three practice difficulties. Fixed an inherited hold-and-release edge when touch input crosses camera views. Cover trim and closed door cues preserve collision and routes.

## Cycle 11

Signal Sweep, persistent touch fill opacity, Memory hotkeys and controller-resume ownership are integrated. Four distant landmarks were refined without modifying existing play geometry or draw-batch counts.

## Cycle 10

Three relay split times, keyboard Q scope, memory playback pace, continuous-path Relay Drill input and non-colliding site markings are integrated.

## Cycle 9

Relay Sprint now saves independent personal-best times and medal progress. Overhead keyboard input supports WASD and held direction for Dash. Three separate reticle palettes and accurate transition-lock HUD improve readability. Roof and cover art no longer mimics active health stations.

## Cycle 8

Relay Sprint provides a real 30-second no-enemy movement challenge. Touch sizes and local history filters persist or reset as intended without changing prior ranked records. Memory playback resumes from the correct cue after focus/suspension, with four updated landmark focal points.

## Cycle 7

Controller menus, Signal Memory and saved cue preferences extend the training and accessibility loop. A paused dash resumes its remaining movement and protection without retaining held input, and skyline updates keep the previous collision and route geometry.

## Cycle 6

In-match gamepad play, recent local run history, and opt-out original cues are integrated. Readable route stripes and venue accents retain prior collisions. Endless debrief shows cumulative relay totals rather than the reset stage of the next circuit.

## Cycle 5

Optional rematch contracts, persistent camera response and inversion, a low-health recovery HUD, and med-station state signs are integrated. Spawn selection skips occupied corners when a viable alternative is available. No change to base scoring or default look gains.

## Cycle 4

Relay Drill gives a repeatable offline practice path. Three sight presets and optional Reduced Motion persist across launches. Fixed interrupted deployment and stale overhead guidance; shared immutable warning cue resources cut memory in the forced 256-actor test. Arena details retain the prior colliders.

## Cycle 3

Endless circuits preserve the live run and add capped difficulty growth, separate scores and optional extraction. Startup settings discard malformed data without overwriting valid choices. Original arena details remain collision-neutral.

## Cycle 2

Scout and Surge alter pressure without changing the Standard rules. Separate records, after-action stats, and direct sector redeploy complete the loop. Burst picker previews are coalesced to one rebuild per frame, and invalid stored score values fall back to zero.

## Cycle 1

Daily dispatch, low-score practice and rank progress shipped together with live cooldown and chain timing. Four arenas gained collision-neutral detail. Fixed terminal outcomes, run clock freeze, touch speed caps and bot waypoint progress.

## Inherited 2.1.0 updates

- Close-view fallback holds until the aim stays clear for 0.14 seconds. Physical walls still trigger immediate cover fallback. The HUD distinguishes both and labels the first-person view accurately.
- Signal Fault guardian has a soft overhead-only rim, distinct from the amber warning cue. There are no new collisions, damage changes or input overrides.

## Integrated

- Endpoint flow and UI: title, separate survivor/sector selection, illustrated
  dispatch screens, large stateful mobile actions, scope/overhead presentation,
  readable touch instructions, defeat/victory and retry.
- Inputs: native Godot touch and desktop mouse, focus/cancel-safe dragging,
  optional left-side actions, aim sensitivity, reduced flashes and Android
  safe-area insets.
- Gameplay: one shared world with overhead and selectable first-/third-person combat, 12 clear relay positions across four
  three-relay deployable missions, four interceptors, map-local saved best
  scores, chains, ranks, attack warnings, and line-of-sight scope assist.
- Third-person readability: shoulder offset and obstruction fallback are separate from the shared aim ray; close targets that would be hidden by the player use the first-person camera. The aiming kit points forward; the simplified shoulder HUD keeps the action hint clear of the avatar. The mobile-safe contact cue grounds actor silhouettes without adding colliders.
- Original presentation: ten updated survivor GLBs with newly detailed helmets, collars and gear; four redesigned faction GLBs; three transit
  props, four refreshed sector layouts with unique ground-level landmarks and brighter relay legibility, original dispatch and loading artworks,
  native glyphs, title mark, and launcher layers. Sector story can be disabled.

## Gates

- Headless regression, synthetic touch and route/dispatch checks are reported
  in TEST_REPORT.md. Real rendered captures are from Godot on Linux, not Android.
- Packaging uses ARM64 Android and an embedded Windows x64 package. A device
  test remains important for launcher masks, touch reach, lifecycle and frame
  pacing; any unverified platform limitations must stay visible on handoff.
- Develop in `overnight-run`. Promote only a green checkpoint with both matching verified packages. Do not overwrite the open PR or existing tags.

## 25.0.0 source follow-up

The entry scene and code are grouped under `scenes/` and `scripts/`, preserving Godot IDs. A reproduced shoulder-camera cover issue now uses the first-person fallback without changing the live game state. See [the test report](TEST_REPORT.md) for the before/after captures and stress coverage.
