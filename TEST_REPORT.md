# Viewbreak 25.0.0 polish QA

75/75 built-in Godot 4.7.2 smoke checks passed in Linux. No gameplay added after v22. New visuals were audited in Linux and input layouts use synthetic fixtures; native Android and Windows play is not claimed.

Subtle opaque rim on all ten courier models without extra meshes or passes, Clinic shelter roof vents, readable optional Dash and Shield timers. Anchor and Guard Drill were excluded.

## Exact v25 delivery checks

- Source, Android game pack and Windows embedded game pack: 75 built-in smoke checks per environment and 43,531 identical supplemental assertions per package using Linux Godot.
- Android ARM64 APK signature, alignment, build 250000, app ID and signer continuity validated. Windows x64 standalone executable ZIP and the bare executable verified by SHA-256. See [checksums](docs/BUILD-SHA256SUMS.txt).
- Stress fixture: 16 repeated loads of all four arenas, up to 64 forced enemies, 1024 view switches, 3182 assertions, no orphan nodes and one root after teardown. Median/p95/max headless input+step: 3376.5, 4834, 14734 microseconds. This is not a graphics frame-time comparison or device FPS.
- Council found no release blocker in gameplay scope, model, loading or HUD/layout review. Replaced a mismatched draft Clinic still with a fresh exact-source render and captured a matched courier comparison.
- Narrow tests covered loading fit, 16:9/wide/asymmetric safe areas, exact camera continuity, survivor poses, model checks and cosmetic-only impact reduction. No physical device input, native launch or Android on-device upgrade was tested.


# Viewbreak 22.0.0 overnight QA

Godot 4.7.2 on Linux. Inputs were synthetic, not a physical device or controller test. Android install/upgrade and Windows runtime unverified.

| Lane | v22 result |
| --- | --- |
| Source | 75/75 smoke, clean editor import and normal boot. Added 64 quick view transitions across four active sectors without losing the player, live bot, clock, HP or score. |
| Integrated | 7,283/7,283 in 16 isolated Linux profiles, including 342 cross-feature checks and all eight routes in each of three layouts. |
| No Guide | Eight scripted no-warp practice wins per tested layout, all sectors and both directions. Existing PB files, Daily, split history and ghost ownership preserved. |
| Paused controls | 418 focused synthetic UI checks including safe margins, pause timer, input owner and multiple ways to return. |
| Relay chime | 138 targeted headless plus 47 rendered property checks using Dummy audio. On preserves original PCM duration; Off only gates successful relay-link cue. |
| Soak | Exact integrated reload lanes: 6,224 checks, 40 deployments and 1,984 view transitions. Heavy wide setup used 64 forced bots and 16 deployments: median/p95/max CPU input+step 3.672/6.001/86.681 ms. Identical same-sector counts, no orphan or active physics objects at menu teardown. Excludes rendering and setup. |
| Artwork | Actual matched 960×540 Linux touch-shaped guardian renders. 125 draw calls in both, identical source geometry, proxy and camera properties. Not verified on mobile hardware shaders. |
| Packages | Both exact embedded game packs passed 75 smoke and 23829 supplemental assertions each in Linux Godot. Aligned signed ARM64 Android build 220000, same signer and app identity, Windows standalone x64 and paired delivery/runtime SHA verified. Actual Android install/upgrade and Windows runtime not verified. |

# Viewbreak 21.0.0 overnight QA

Godot 4.7.2 on Linux. Input events were synthetic; no physical device/controller, Android installation or OS-level Windows launch verified.

| Lane | v21 result |
| --- | --- |
| Source | 71 smoke, clean normal boot and editor import. |
| Integrated | 1,693/1,693 independent checks; 174 combined checks across three desktop/phone-shaped configurations, three fresh launches per configuration. Both preferences persisted and reset, leaving unrelated modes and scores untouched. The legacy pad menu fixture now checks the new route selector and cycles it; 31/31 in each layout. |
| Sector Drill | 231 integrated assertions, all four boards cleared with desktop/synthetic touch inputs; actual Linux render displays the sector selector. |
| Bold relay | 907 targeted integrated checks including safe margins, mirrored controls, and legacy preference. Synthetic layout, not a native phone capture. |
| Brief readiness | 273 integrated audio property checks plus a separate rendered 91-check settings pass using Dummy audio; actual hardware speaker output not tested. |
| Sprint saves | Prior v20 overwrote 18/18 unreadable fixture files on a subsequent victory. v21 preserved all original bytes and otherwise valid records; 108 checks. Valid save operation restored after repairing and loading. |
| Artwork | Matched Linux captures show Cinder Clinic relay brackets with 2.85× as many dark cropped pixels, a visibility proxy. 220 routes, 70 colliders and 4,800 motion digests unchanged. |
| Packages | Both exact embedded game packs passed 71 smoke and 20001 supplemental assertions each in Linux Godot. Aligned signed ARM64 Android build 210000, same signer and app identity, Windows standalone x64 and paired delivery/runtime SHA verified. Actual Android install/upgrade and Windows runtime not verified. |

# Viewbreak 20.0.0 overnight QA

Godot 4.7.2 on Linux. Inputs were synthetic; no physical phone/controller or native Windows launch verified.

| Lane | v20 result |
| --- | --- |
| Source | 71/71 smoke, clean normal boot and editor import. |
| Skimmer | 804 targeted assertions plus render fixture: Surge-only regular variant, normal reward, faster movement, longer warning and no boss/Sprint contribution. |
| Readiness audio | 129 assertions for optional cooldown cues, volume controls and cold-load preference. No speaker output test. |
| Sprint times | 99 assertions for read-only Original/Reverse results and correct medals across all sectors. |
| Pad ownership | 396 checks including immediate disconnect on retry: 48 of 144 targeted v19 inputs failed, corrected in v20. |
| Independent | 1,785 combined and targeted checks including 24/24 scripted WASD Sprint clears, shared record reload, and 54 ghost regressions. |
| Artwork | Two genuine Linux Godot screenshots, same route/collider signatures and no added draw batches. |
| Packages | Both exact embedded game packs passed 71 smoke and 18365 supplemental assertions each in Linux Godot. Aligned signed ARM64 Android build 200000, same signer and app identity, Windows standalone x64 and paired delivery/runtime SHA verified. Actual Android install/upgrade and Windows runtime not verified. |

# Viewbreak 19.0.0 overnight QA

Godot 4.7.2 on Linux. Mouse, touch, keys and gamepad events are synthetic. No physical controller, Android installation or actual Windows runtime verified.

| Lane | v19 result |
| --- | --- |
| Source | 71/71 smoke, clean boot and staged editor import. |
| Sprint ghost | 54 integrated checks, plus rendered Linux touch sample. Opt-in Retry with ghost, trace cap of 302 samples, active-play clock, pause/scope hide/restore and route identity. No collision, score or file-writing side effects. |
| Gamepad and Dash | 327 targeted pad-speed and 193 analog Dash checks in the integrated suite. New saved gain affects only normalized right-stick output. Earlier wrong-direction dash reproduced at small-but-valid analog movement and fixed without changing mouse dead-zone response. |
| Signal Sweep comparison | 258 integrated and 86 rendered assertions for per-pace comparison, zero score, no persisted data, focus and leaving/re-entering practice. |
| Combined | 1,057 passing integrated checks. Actual simulated WASD reverse wins, ghost retry, 35s paused clock check, scope transitions, analog Dash, and separate Quick/Steady statistics. |
| Artwork | Real matched Linux Godot captures show Falling Signal’s ringed planet clearing the skyline, with 220 route and 70 collision digests unchanged. No new draw batch. |
| Packages | Both exact embedded game packs passed 71 smoke and 17057 supplemental assertions each in Linux Godot. Same Android signing identity and aligned ARM64 build 190000; standalone Windows x64 executable and delivery/runtime SHA verified. The initial external size fixture selected the new Pad look menu row instead of the touch-size button because both read “Default” (6 of 486 checks). The selector now ignores option menus. Full exact-pack reruns passed; no shipping source or binary changed after export. Native launch/upgrade was not tested. |

# Viewbreak 18.0.0 overnight QA

Godot 4.7.2 on Linux. Input events were synthesized; no physical controller, phone or native Windows launch was verified.

| Lane | v18 result |
| --- | --- |
| Source | 71/71 smoke, clean normal boot and staged editor import. |
| Sprint retry pace | 69 headless and 23 rendered assertions for equivalent route, pause/retry, partial previous splits and result deltas. Local PB schema and ranked scores unchanged. |
| Personal waypoint | 81 integrated keyboard/phone-shaped checks, plus actual Linux desktop UI capture. G marks or clears; the marker hides in combat, restores overhead, and cannot autowalk or affect the run clock. |
| Large notices | 288 integrated layout/property checks and 100 rendered, including mirrored large buttons, critical health, rematch timer and persistence. |
| Controller Recall | 183/183 on v18 vs 108 failed on v17 in the same targeted fixture. The first A after playback now answers anchor 01 rather than activating Back. |
| Independent combined | 822/822. Actual scripted action sequence connects Daily Sprint, timed-out retry, waypoint state, notice layout and controller Recall. |
| Artwork and clip | 220 route, 70 collider and 4,800 scenery samples matched v17; no new draw batches. Actual Linux clip verified G waypoint across Q scope, clock 1.3→4.9 seconds, and explicit clear. |
| Packages | Each exact game pack passed 71 smoke and 16156 supplemental Linux-hosted checks. Build 180000, Android signing continuity and delivery/runtime SHA verified. No native launcher or actual Android update verified. |

# Viewbreak 17.0.0 overnight QA

Godot 4.7.2 on Linux. Touch and controller inputs were simulated; native runtime, speaker output and hardware were not tested.

| Lane | v17 result |
| --- | --- |
| Source | 71/71 smoke, clean staged import and normal menu boot. |
| Daily Sprint | 96 integrated assertions across three layouts. All eight sector/direction combinations, UTC rollover, retry retaining shown route, and normal Mission restoration verified. No public scoreboard or new personal-best schema. |
| Relay compass | 828 integrated assertions and separate safe-area cases at 16:9 and 20:9. All direction octants, final relay hides stale bearing, old distance display kept as default. |
| Pulse audio | 129 integrated assertions; original cue plays only at warning onset, respects mute/volume/length, and does not restart accidentally on resume. Not a device speaker test. |
| Controller background | 288/288 after fix versus 144 failing assertions in v16's 288-check fixture; actual synthetic Start/B/confirm sequences no longer resume when either lifecycle state is inactive. |
| Combined and footage | 1,467 independent checks. Real rendered scripted touch run selected December 12 UTC, Rift forward, and finished all relays in 6.367s. Same 220 path, 70 collider and 4,800 motion digests for scene art. |
| Packages | Both exact Linux game packs passed 71 smoke and 15508 supplemental checks. Signed/aligned build 170000, app ID, prior signer, runtime and delivery SHA verified. Native launch/update untested. |

# Viewbreak 16.0.0 overnight QA

Godot 4.7.2 on Linux. Input was synthetic; no Android, Windows or physical-controller execution was verified.

| Lane | v16 result |
| --- | --- |
| Source | 71/71 smoke, clean staged editor import and normal headless boot. |
| Pulse cadence | 348 integrated assertions across three synthetic input layouts; third circuit only, one hit per volley, fresh warning, alternating 1.35/2.45 seconds, pause and shared volley gate. Separate 116-check rendered Linux fixture passed. |
| Timed rematch | 420 integrated checks. Completion on or before 120.00 seconds succeeds; 120.01 misses without ending the run or changing its score. Pause time does not count. |
| Pad dead zone | 291 targeted integrated checks plus 87 mixed. Tight/Default/Wide, radial diagonal, persisted values, ownership and release. Existing default response retained. |
| Sweep focus | 102 integrated checks. Previously leaving a port focused after expiry could hide Replay focus; controller now focuses Replay while intentional Back and pointer behavior remain. |
| Combined and graphics | 1,500 independent checks. Tested three circuits in one arena, paused Pulse timing, timed extract, controller settings reboot and practice focus. Same 220 route, 70 collision and 4,800 motion digests; static markings do not add a draw batch. |
| Actual footage | Staged third-circuit Pulse clip in Linux Godot showed a real 12-HP hit across the camera change while clock and player continuity held. Early capture assertion falsely rejected legitimate combat damage; corrected in the recording fixture only. |
| Packages | 71 smoke and 14,104 supplemental checks per exact Linux game pack. App and signer continuity and build 160000 verified; runtime/delivery SHA exact. No native update or platform runtime. |

# Viewbreak 15.0.0 overnight QA

Godot 4.7.2 on Linux. Input was synthetic; native Windows/Android launches are not verified.

| Lane | v15 result |
| --- | --- |
| Source | 71/71 smoke, normal headless boot, clean staged import. |
| Reverse Sprint | 126 checks per desktop/two touch layouts, plus rendered touch. All four real physics routes completed without teleporting. Reverse PB persistence, splits, timeout, pause and retry are separate from original Sprint, ranks and Recent runs. |
| Keyboard actions | F and Space use existing interact/fire/dash/shield actions, fresh edges only. Focus, echoes, paused state and a target view that changed before release do not dispatch stale input. |
| Field supply choice | 69 headless and 23 rendered assertions for existing cooldown reduction or alternative +8 HP capped at 100, sharing the charge. No auto-heal, full-health waste, or Mission/Sprint effect. |
| Objective hint | v14 baseline failed 24/228 assertions after guiding players to already-linked relays; v15 passed all 228 across three layouts. |
| Integrated review | 1,224 passing assertions. All 24 live WASD route exercises completed across four arenas, both directions and three input layouts; original and reverse records reloaded separately. |
| Graphics and capture | 220 route, 70 collision and 4,800 motion hashes match v14; scene batch counts unchanged. Current Linux clip shows a real 3→2→1 run, 10.367s scripted touch time and a separate Reverse best. |
| Packages | Each exact Linux-hosted pack passed 71 smoke and 12,892 supplemental checks; app ID, signer, build 150000 and delivery SHA verified. No native launch or device upgrade. |

# Viewbreak 14.0.0 overnight QA

Godot 4.7.2 on Linux. Input events were synthesized. Native Android and Windows launches remain unverified.

| Lane | v14 result |
| --- | --- |
| Source | 71/71 smoke, clean import and headline-menu launch. |
| Field charge | 87 targeted headless checks and 29 rendered touch assertions. Once per circuit, no stacking or empty use, both timers reduce by at most 2s, no direct HP/point change. Mission and Sprint remain outside the feature. |
| Rematch meter and Sweep | 1,569 integrated rematch HUD and 330 Sweep/pace checks in the independent suite, with additional render and safe-area fixtures. Progress avoids notices and objectives. Sweep's 20-second Standard pace is unchanged. |
| Multitouch handoff | v12 and v13 each reproduced 12/96 state/ability failures when releasing a held Dash after a second-finger Scope change. All 96 original checks passed with the v14 cancellation fix. |
| Combined review | 2,240 passing targeted and cross-feature checks. Verified fresh Shield after a cancelled touch, both hands, three sizes, charge only once and rematch progress surviving pause. |
| Scene and footage | 300 cover/cue non-overlap checks and 220 route, 70 collision and 4,800 motion digests unchanged. Real Linux capture demonstrated both cooldowns dropping 2.000s, followed by extraction. |
| Packages | Both exact embedded game packs passed 71 smoke plus 12173 supplemental assertions. Signed, aligned APK build 140000 retains app ID and signer. Native platform launch and actual Android update remain untested. |

# Viewbreak 13.0.0 overnight QA

Godot 4.7.2 on Linux. Controller and touch inputs were synthesized; no native Android or Windows execution is claimed.

| Lane | v13 result |
| --- | --- |
| Source | 71/71 smoke, clean normal launch and staged editor import. |
| Signal Sweep | 177 integrated input checks, plus rendered synthetic touch and an automatic timer test. Real Linux clip reached the summary after the full 20-second practice round: 21 scripted catches, no wrong clicks and two escaped signals. No rank/history write. |
| Memory shortcuts | 90 checks in the integrated suite for top-row/keypad 1–4 and R, replay, held keys, modifiers, focus and inactive states. Prior focus and pace preserved. |
| Touch opacity | 1,284 checks across two synthetic touch layouts, including reloads, both handednesses and all three target sizes. Only idle fill dims; text, outlines, pressed/cooldown state and default geometry stay intact. |
| Controller lifecycle | 252 checks for immediate disconnect after resume across Start, A and B, with original or replacement pads in Mission and Sprint. The v12 frozen baseline failed 72 of those assertions. |
| Combined and arena | 2,834 integrated checks. 220 route hashes, 70 colliders, 4,800 motion samples and scene batch counts match v12; eight rendered captures verified the revised distant landmarks. |
| Packages | Each exact embedded pack passed 71 smoke and 10,268 supplemental checks. Export inspection found no QA/script harness files in either runtime. APK build 130000 remains signed and aligned with the prior signer; no device upgrade test. |

Known inherited edge: holding the touch Dash target, entering Scope with a second finger, then releasing the first could spend Shield. The independent v14 audit reproduced this on v12 and v13 (12/96 failures per version); the cancellation fix is staged for v14.

# Viewbreak 12.0.0 overnight QA

Godot 4.7.2 on Linux. Input events were synthesized; no physical controller, Android deployment, or native Windows launch was verified.

| Lane | v12 result |
| --- | --- |
| Source | 71/71 smoke, clean normal launch and staged editor import. |
| Sprint splits | 88 checks in each of desktop and two touch layouts plus rendered touch. Timeout partial splits, pause time, scope continuity, retry reset and current PB schema covered. Scripted live-physics routes finished all four arenas without teleporting. |
| Scope input | Q, right-mouse takeover, offset releases, focus loss and controller handoff tested. 449 targeted checks in the independent combined matrix, including 400 alternating transitions in the separate focused probe. |
| Memory pace and Relay Drill | 213 pace headless assertions, 71 rendered, and 63 crossing/tap regressions. Fast pointer events now link a crossed ring without granting hovering, wrong order or a finger-lift bridge. Default pace and focus suspension behavior preserved. |
| Independent integrated matrix | 1,514 pass (1,205 targeted, 309 cross-feature). 12/12 keyboard-driven Sprints, all four sectors and three layouts, saved PB equality and return to normal Mission. |
| Arena and footage | 220 route/path hashes, 70 colliders, 4,800 scenery samples and batch counts unchanged. Actual Linux photo proof shows the inlays in both views. Captured scripted touch splits of 1.017, 3.817 and 6.350 seconds; not human timing. |
| Packages | Both exact game packs passed 71 smoke plus 8444 supplemental assertions. Signed/aligned APK build 120000 preserves app ID and prior signer. Native target execution and update are not verified. |

# Viewbreak 11.0.0 overnight QA

Godot 4.7.2 on Linux. All touch, keyboard and controller events are synthetic. Native Android/Windows launches remain untested.

| Lane | v11 result |
| --- | --- |
| Source | 71/71 smoke assertions twice after integration, clean normal headless launch and staged editor import. |
| Sprint personal best | 98 checks per desktop and two touch layouts, plus 98 rendered touch checks; ties, timeouts, slower runs, simulations, failed saves and malformed data preserve prior bests. Ranked scores and Recent runs remain isolated. |
| WASD | 88 lane checks across desktop and wide synthetic touch. Independent routed WASD events finished 12/12 live-physics Sprints, no teleport, all 36 relays and 141/141 combined checks with persisted settings/PBs and return to Mission. Not human completion times. |
| Reticle | 129 headless and 55 rendered checks, including actual pixel pigment and outline spot checks in all shapes and lock states. Classic is unchanged. |
| Dash readiness | 168 targeted checks confirm the HUD respects the existing brief return guard while Shield remains immediate. Corrected prior stale QA width assertion; 672 saved-size checks passed. |
| Graphics and footage | 112 route hashes, 70 colliders and 4,800 scenery motion samples unchanged. Verified actual rendered Gold PB (6.350s scripted touch, no teleport) in fresh Linux profile. |
| Overload | 1,697 pass, 8 scene loads, 1,024 cumulative actors and 64 view switches in Linux headless; not native performance. |
| Packages | Both exact embedded packs passed 71 smoke and 7508 additional checks, Android identity/signer/code 110000 and SHA-256 retention verified. Actual Android update and native Windows/Android execution not tested. |

# Viewbreak 10.0.0 overnight QA

Godot 4.7.2 on Linux. Touch and controller events were simulated; native Android and Windows execution remain untested.

| Lane | v10 result |
| --- | --- |
| Source entry point | 71/71 smoke, clean normal headless launch and final staged editor import. |
| Relay Sprint | 62 assertions each on desktop and two touch layouts for three relays, exact timeout, no combat spawns, pause/retry, normal Mission restoration and unchanged ranks/history. Scripted live physics routes cleared all four arenas without player teleport. |
| Touch targets | 888 synthetic touch assertions across 1280×720 and 1600×720, including actual button taps, both hands, timing clearance and persisted sizes. Rendered Large right and Compact left have clear HUD labels and no clipping in the samples. |
| Recent runs | 954 checks across three layouts, all 20 filter combinations, preserved order and byte-identical saved records. Actual Linux render at 1280×720 showed all eight rows. |
| Memory interruption | 84 synthetic lifecycle assertions passed (v9 repro: 16/28 failed). A missed clue is no longer silently skipped through app suspension or focus loss. |
| Arena and independent review | 112 walk paths, 70 collider signatures and 4,800 motion samples unchanged. Independent mixed 96/96 and wide targeted 852/852; checked Sprint→Mission, touch resize, history isolation, layout and practice focus. |
| Exact-build footage | Real Linux Godot Sprint entered through the picker, then scripted touch dragging completed 3/3 relays in 6.35 seconds with no enemies. Not a human time or a phone recording. |
| Packages | 71 smoke and 6,622 supplemental assertions in each embedded pack, including two synthetic touch size layouts. Full payload comparison matched 134 runtime paths after normalizing one generated Main node ID. Signed/aligned Android build 100000 keeps the prior signer and app ID. No native launch or device upgrade test. |

# Viewbreak 9.0.0 overnight QA

Godot 4.7.2 on Linux. Controller and touch events were synthesized. No physical controller, Android device, Windows launch or target-device sound output was tested.

| Lane | v9 result |
| --- | --- |
| Source entry point | 71/71 smoke checks, normal launch and a clean final editor import. |
| Controller menus | D-pad, A/B, modal focus and disabled controls covered in three layouts. Linux render uncovered a filled outline that hid button text; the frozen source uses a transparent center, visually rechecked. |
| Signal Memory | 140 checks per desktop, normal touch and wide touch layout, plus a separate 140-check Linux render. Real playback advances without manual stepping, including a 163-frame fixed-60 Hz timing probe. Actual 8.57-second Linux capture cleared three anchors then opened a four-anchor round. |
| Sound preferences | 85 Linux headless checks and 28 in rendered synthetic touch: persisted volume/length, immediate muted preview, and legacy default waveform preserved. |
| Pause regression | 300 checks across all four maps and three synthetic input layouts. Interrupted dash preserves remaining movement and protection, but held input still clears; an ordinary restart discards it. |
| Combined review | 519 mixed and 295 targeted independent checks. Tested all five Memory rounds via gamepad input, focus/Back and Settings integrations, and dash/game state across pause. |
| Graphics | Eight Linux renders; 112 route order hashes, 70 collider signatures and 4×1,200 scenery-motion samples unchanged. No new draw batches or animation ticks. |
| Overload soak | 15,681 passing checks, 32 scene loads, 736 camera switches, 256 forced concurrent actors (8,192 cumulative), and 2,880 sampled steps. CPU step median 9.51 ms, p95 15.79 ms, maximum 169.49 ms in this Linux headless sample; not a device frame-rate claim. |
| Packages | Each exact APK/EXE embedded game pack passed 71 smoke and 4492 additional assertions. Signed, aligned Android build 90000 retained app ID and prior signer; on-device update and native Windows/Android execution remain untested. |

# Viewbreak 8.0.0 overnight QA

Godot 4.7.2 on Linux. Controller and touch inputs were synthesized. No physical controller, Android device, Windows launch or on-device sound output was tested.

| Lane | v8 result |
| --- | --- |
| Source entry point | 71/71 smoke assertions, normal headless launch and clean staged editor import. |
| Gamepad | 100 synthetic assertions across desktop and two touch layouts for dead zones, movement/look, actions, ownership handoff, view hints, disconnect, pause and reset. Menus intentionally use mouse/touch. |
| Recent runs | 216 headless checks across three UI layouts and 72 rendered touch checks. Validated last-eight cap, order, dates, malformed file handling, local persistence and unchanged leaderboard. |
| Sound | 75 assertions across three UI layouts. Generated four original PCM signals; validated gain envelope, event selection, mute and setting persistence. No target-device audio claim. |
| Relay totals and visuals | 240 debrief checks across desktop and synthetic touch. After extraction, one finished circuit shows 3 total relays; after two circuits plus two links it shows 8. Actual Linux renders show route markers in all four venues. 112 routes, 56 dispatch and 100 station checks; same 70 collider signatures and existing scenery batches. |
| Independent combined review | 817/817 on the final HUD version: gamepad interaction, sound selection, no duplicate row or sound on completion, truthful relay totals, muted defeat and accessible history layout. A private fixture’s immediate audio shutdown warning cleared after letting the mixer teardown settle. |
| Overload | 1,697 passing checks, eight scenes, 1,024 cumulative enemies, 240 steps and 64 camera switches in Linux headless. The stress sample is not device FPS. |
| Packages | Exact APK and EXE game packs passed 71 smoke and 3,582 additional assertions each. Of 132 runtime paths, 131 hashes directly matched and the main scene matched after normalizing one generated node ID. Signed APK code 80000 retains the prior app ID and signer. Only eligibility for an update is inferred; no physical install or Windows launch was performed. |
| Footage | A 16-second staged Linux Godot clip captured the actual local history row and mixed cue audio. It does not test target-device sound. |

# Viewbreak 7.0.0 overnight QA

Godot 4.7.2 on Linux. Touch uses Linux synthetic events/layouts. Neither platform binary ran natively.

| Lane | v7 result |
| --- | --- |
| Source | Normal launch and all 71 smoke assertions passed. The camera smoke also passed with a saved inverted profile without rewriting it. |
| Rematch goals | 88 checks each on desktop, normal touch and wide touch: three goals, ties, reset, real input to rematch, Mission victory, Endless extraction and loss with a successful side goal. |
| Camera response | 187 desktop and 186 checks per touch layout; default gains match v6; touch event segmentation preserves the same net camera adjustment. |
| Health and world cues | 68 HUD assertions per desktop or touch layout. 100 station checks per layout; 12 sites, neighbor isolation, restart, sign visibility and real pickup recovery. 112 route pairs and all 70 static collider signatures preserved. |
| Spawn spacing | 472/472 deterministic fixture checks, compared with 83 failures on v6 when arrivals were forced into the same tick. Short occupancy scan with a busy fallback; 1,697 overload checks passed. No claim of a fully deterministic game simulation. |
| Independent combined review | 264 checks across desktop and synthetic touch in four sectors and both formats. Verified the goal survives pause/settings and replay restores signs and health while retaining preferences. |
| Package | APK and EXE embedded packs: 71 smoke, 2,743 cycle-5 checks per pack, plus prior depth/soak lanes. Android app ID and debug signer match 2.1.0 and v6; build 70000 aligned as verified. Platform runtime and on-device save retention are untested. |
| Footage | 14-second staged excerpt captured in Linux Godot, including a same-run first-person switch, extraction and actual rematch launch. |

# Viewbreak 6.0.0 overnight QA

Godot 4.7.2 on Linux. Touch below means synthetic input/layout, not an Android device.

| Lane | v6 result |
| --- | --- |
| Source smoke and cold start | 71/71 smoke assertions, normal 90-frame launch, and a clean final staged editor import. |
| Accessibility | Desktop 30/30, wide touch 29/29 on integrated source. Independent lane also passed normal touch 29/29 and inspected rendered desktop and wide touch settings. Reticle, reduced motion, pause and reboot were exercised. |
| Relay Drill | 17 desktop and 18 synthetic touch assertions passed. A separate rendered touch event sequence linked all nodes and completed the exercise; Android Back was synthesized on Linux. |
| Loading lifecycle | 14/14 desktop and 14/14 wide touch; a backgrounded deploy starts paused until explicit Resume. Desktop overhead guide no longer shows stale combat controls. |
| Integrated review | 168 passing checks across desktop, normal touch and wide touch. All four sectors checked with Surge + Endless, left-handed layout, Ring, reduced motion, drill focus/back, loading interruption, camera, extraction and restart. |
| Stress and graphics | Forced 256-actor cue resources 768→3 meshes and 768→3 paints, 8.36 MiB lower Godot static allocation delta in the controlled comparison; no FPS improvement claim. All 70 collider transforms/sizes matched v5; 112 route pairs and 56 dispatch checks passed in the arena lane. |
| Export | Signed/aligned ARM64 APK (60000), standalone x64 EXE in a ZIP. Each exact embedded pack passed 71 smoke checks, 190 additional cycle 4 checks, model/source parity and 1,035 session checks over 7,200 steps. Same app ID and signing certificate as the 2.1.0 package; an actual Android upgrade, data retention and Windows execution remain untested. |
| Current footage | A 12.57-second staged Linux render verified a camera switch preserved player, health and score while the clock advanced, then showed a cleared circuit and extraction. |

# Viewbreak 5.0.0 overnight QA

Godot 4.7.2 on Linux. Native Android/Windows launches and device frame pacing are not claimed.

| Lane | v5 result |
| --- | --- |
| Smoke | 71 source and package assertions, including switching between Mission and Endless on the picker. |
| Endless mode | 1,057 assertions each on desktop and wide synthetic touch, 32 circuits per lane, alternate routes, release/re-entry guard, capped boss HP, 8 HP recovery, stable camera state and optional extraction. Fixture used real collision with scripted positions and cooldown acceleration. |
| Endless presentation | 20 checks in each of desktop and two synthetic touch layouts. Linux render at 1600×720 passed the menu, Extract lock/enable and debrief checks. |
| Settings robustness | 20 desktop and 20 synthetic touch assertions in empty temporary user roots. Verified invalid types and finite validation without discarding valid neighbors. |
| Extended session | 120 menu deployments, restarts and focus/pause interruptions; 86,400 live physics steps, 61,812 with naturally spawned enemies, 2,160 shots and 1,440 camera samples. 9,587 assertions, zero failures. Sampled scene teardown stays at 212 nodes, zero orphans and 281 resources; static bytes +436,344 between first warm and final sample before flattening late in the agent run. No leak-free guarantee or native FPS claim. |
| Visual/route | All 112 routes and collision signatures matched v4. Actual Linux view screenshots cover all four arenas. |
| Export | Same frozen source, 16 KiB-aligned development-signed ARM64 APK (build 50000), standalone Windows x64 EXE in ZIP. Exact game packs verified in Linux with previous camera, restart, touch and route suites plus Endless and settings regressions. |

See [checksums](docs/BUILD-SHA256SUMS.txt) and [overnight log](OVERNIGHT_LOG.md).

---

## Previous checkpoints

# Viewbreak 4.0.0 overnight QA

Linux Godot 4.7.2, Compatibility renderer for visual checks. Source and both exported game packs are tested separately. No native Android/Windows launch claim.

| Lane | v4 result |
| --- | --- |
| Smoke | 69 assertions including the new difficulty selector, startup and core play. |
| Difficulty and telemetry | 396 desktop + 396 synthetic touch assertions across three difficulty modes and four sectors, including real projectile hits, misses and spawn pressure. |
| Debrief | 35 checks each in three input layouts; direct return to sector selection verified. |
| Disk scores | 77 on desktop + 77 in wide synthetic touch; score namespaces stay distinct, lower scores do not replace bests, malformed values are ignored without a runtime error. |
| Rendered picker burst | Actual Linux llvmpipe: five rounds and 140 rapid selections; no growth during the fixture (23,855,291 texture bytes and 127 nodes per sample) and no shutdown leak report. Baseline had 112 shutdown texture messages across the same four-cycle comparison; spaced inputs did not reproduce growth. |
| Arena scenery | Four independent 1,200-tick animation samples, 112 navigation paths and unchanged static collider signatures. Arena captures are Linux simulated touch. |
| Sustained load | 1,697 checks across eight forced scenes, 128 live bots, 1,024 cumulative, 64 swaps. This does not represent ordinary gameplay or native-device FPS. |

See [checksums](docs/BUILD-SHA256SUMS.txt) and [overnight log](OVERNIGHT_LOG.md).

---

## Previous checkpoints

# Viewbreak 3.0.0 overnight QA

Godot 4.7.2 on Linux. The same project opened normally and passed the actual `--smoke-test` entry point. An independent reviewer ran the integrated source separately.

| Lane | v3 result |
| --- | --- |
| Boot and smoke | 66 assertions, including Daily dispatch and Practice weakest; clean and with a stored third-person preference. |
| Terminal outcomes | Three regression checks for lethal-projectile ordering, clock freeze, and no damage after defeat. |
| Navigation and controls | Six regression checks; four previously oscillating bot routes advance without reversals; touch movement peaks at 7 m/s while Dash stays at 17 m/s. |
| Picker | 109 desktop and 109 wide synthetic-touch checks; 40 unique UTC pairings, records, rank thresholds, touch navigation. |
| HUD | Ten desktop and 224 wide synthetic-touch checks on cooldown phase, chain bonus and relay placement. |
| Live switching | 288 switches and 1,413 checks on wide synthetic touch in the independent run. |
| Overload | 32 scene loads, 8,192 bots cumulatively, up to 256 live, 2,880 fixed steps, 736 switches, 15,681 checks, zero failures. Median 11.44 ms, p95 18.43 ms and max 238.63 ms per Linux headless step under artificial overload. Each teardown returned to one viewport node and 282 resources. Sampled static memory grew 81,276 bytes from first to last cleanup; this is not a leak guarantee or device frame pacing. |
| Package verification | ARM64 APK Android min 24 / build 30000 with test signing; standalone Windows x64 EXE in ZIP. Exact packs pass smoke, both new outcome and movement suites, picker/HUD, and the prior camera, relay, faction, switching and navigation checks under Linux Godot. Native Android/Windows launch and performance remain untested. |

See [package checksums](docs/BUILD-SHA256SUMS.txt) and [overnight log](OVERNIGHT_LOG.md).

---

## Historical 2.1.0 verification follows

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

### Open rendered finding, separate from headless results

Linux llvmpipe same-frame picker-spam fixture retained 9,786,672 bytes of
texture memory across 14 preview rebuilds in the unchanged baseline; v3 emitted
the same 28 shader-side texture messages on exit. Six spaced-input rounds were
stable for both. No native GPU claim. Fix is queued for the next cycle.

### Exact 4.0.0 exports

The ARM64 APK (40000) and standalone Windows EXE use the same frozen game
source. Both game packs passed 69 smoke assertions, format-independent score
round-trips, modes, results, HUD, view-switch and prior camera/relay/navigation
lanes in Linux Godot. Development APK signing/alignment and Windows PE/PCK were
verified. The prior launcher-themed compatibility warning does not indicate a
native install test. Native operating system launch and performance remain open.

## 25.0.0 source follow-up: layout and shoulder-camera cover

- Moved 17 scripts, their 17 UID files, and the entry scene. Updated 90 tracked paths in place. The shader materials, arena geometry, control mappings and save keys were not changed by the move.
- Reproduced a Floodline case where the offset shoulder camera projected a lock onto the opaque bus hiding its target. The existing first-person cover fallback now also checks visibility from the shoulder camera. A focused regression went from 6 failures to 25/25 checks passing. Aim lock, selected combat preference, and normal overhead exit are intact.
- [Before](docs/screenshots/v25-shoulder-cover-before.jpg) and [after](docs/screenshots/v25-shoulder-cover-after.jpg) are genuine rendered Linux Godot captures with synthetic touch. Another 20 rendered camera states were visually unchanged.
- Independent Linux input stress passed 2,847 checks: 90 pause/settings cycles, 30 controller disconnections/reconnections, and 100 touch-drag/focus cycles. No stuck input or blocked resume reproduced. Physical-device behavior remains untested.
- The organized source with the fix passed 10,766 checks across smoke and the targeted camera, reload, route, pause, touch, controller-retry, loading, and aspect suites. The soak forced 64 bots over 16 deployments and 1,024 view switches; teardown returned to the root with no orphans. Its Linux timings are headless input/step timings, not device FPS.

### Final public builds (tag v25.0.0)

- 75 smoke checks and 43,606 supplemental checks per exact Android and Windows game pack in Linux Godot, including the shoulder-camera regression.
- Android package name and signing identity are unchanged. Android build 250001 is newer than the original 250000 package. This is static upgrade verification, not an on-device upgrade test.
- The original v25 playtest report above applies to the old tag; its checksum file remains frozen in that tag. Current downloads use the new checksums.
