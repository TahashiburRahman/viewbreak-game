# Viewbreak 23.0.0

**Plan from above. Fight at street level.**

![Viewbreak title menu, with the courier and launch options](docs/screenshots/title.png)

Viewbreak is an offline Godot survival game for Android and Windows. Scout from overhead, then drop into first- or third-person combat. All three views share the same survivor, enemies, position, health, and objectives.

## Review builds

| Platform | Viewbreak 23.0.0 package |
| --- | --- |
| Android (ARM64, Android 7+) | `Viewbreak-23.0.0-Android.apk` · signed test APK, build 230000 |
| Windows (x64) | `Viewbreak-23.0.0-Windows-x64.zip` · extract the standalone `Viewbreak.exe` |

Review packages are delivered separately. This page does not claim a public release download. See [package checksums](docs/BUILD-SHA256SUMS.txt), [what was tested](TEST_REPORT.md), and the [overnight experiment log](OVERNIGHT_LOG.md).

## Latest gameplay clip: a personal waypoint (18.0.0)

[![Desktop overhead waypoint shown on the active map](docs/screenshots/viewbreak-18.0.0-waypoint.jpg)](docs/video/viewbreak-18.0.0-waypoint.mp4)

[Watch the 7-second waypoint excerpt](docs/video/viewbreak-18.0.0-waypoint.mp4). A scripted desktop key press places the marker; it hides in combat and returns in overhead without resetting the same run, then clears on G. Recorded in Linux Godot, not native Windows footage.

## Precision Sweep, larger HUD text and Lower FX (23.0.0)

Signal Sweep’s **Precision** pace introduces clearly marked decoys. Catch the live port without touching the decoy to keep your streak. **Larger text** increases core HUD readability without growing touch buttons. **Lower FX** reduces only impact sparks. Both settings are off by default.

[Falling Signal relay markings, overhead and scoped](docs/screenshots/v23-falling-signal-peaks.jpg)

## No Guide practice, paused controls and Relay chime (22.0.0)

After a regular Sprint, choose **No Guide** to practice the same route without HUD direction prompts. The in-world relay stays visible and your usual times stay untouched. **Pause → Controls** opens a reference without resuming. **Relay chime** in Settings can mute just the successful-link sound.

[No Guide, synthetic touch route](docs/screenshots/v22-no-guide.jpg) · [Signal Fault guardian edge lighting](docs/screenshots/v22-rift-guardian.jpg)

## Sector drill boards, Bold relay and brief cues (21.0.0)

**Relay Drill** can switch among the four sector layouts or the original starter board. **Bold relay** in Settings gives the direction arrow and goal label more contrast. **Brief** keeps optional Dash and Shield ready sounds short. If a local Sprint times file is unreadable, the game leaves it intact rather than overwriting what could be recovered.

[Sector Drill gameplay](docs/screenshots/v21-sector-drill.jpg) · [Cinder Clinic street-level relay approach](docs/screenshots/v21-clinic-relay.jpg)

## Surge Skimmer, Sprint times and ability cues (20.0.0)

On **Surge**, look for a lime-ringed Skimmer among regular enemies. It moves faster but takes one hit, with a longer warning. Standard and Scout are unchanged. **Recent runs → Sprint times** compares local Original and Reverse times and medals. **Ability-ready sounds** in Settings is optional and off by default.

[Skimmer gameplay fixture](docs/screenshots/v20-skimmer.jpg) · [East and west sector markings](docs/screenshots/v20-edge-markings.jpg)

## Sprint ghost, pad look speed and Sweep comparison (19.0.0)

[Sprint ghost in the Linux touch layout](docs/screenshots/v19-sprint-ghost.jpg) · [Falling Signal’s ringed planet](docs/screenshots/v19-ringed-planet.jpg)

Select **Retry with ghost** after a Sprint to compare with a pink trace of your previous attempt on that route. The trace is optional, noncolliding and session-only. Settings now has a separate **Pad look** speed. Signal Sweep compares with your previous completed round at the same pace while practice stays open.

## Sprint retry pace, personal waypoint and larger notices (18.0.0)

[Large notice layout](docs/screenshots/v18-large-notices.jpg) · [South landmark details](docs/screenshots/v18-south-detail.jpg)

Retry a Sprint to compare each relay split with your last attempt on that exact route. On desktop, press **G** in overhead to pin a personal waypoint at the cursor. It is a marker, not an auto-walk command. **Large notices** is an optional saved display choice.

## Daily Sprint, relay compass and Pulse cue (17.0.0)

[Floodline’s ferry halls](docs/screenshots/v17-ferry-halls.jpg)

**Daily Sprint** in the map picker rotates sector and direction by UTC date. Retry keeps the displayed route, with the existing local practice best and no online leaderboard. Turn on **Relay compass** in Settings to show a bearing with the overhead distance. Pulse warnings now have a distinct cue that respects the sound settings.

## Pulse interceptor, timed rematch and pad dead zones (16.0.0)

[Sector edge markings](docs/screenshots/v16-sector-edges.jpg)

The **Pulse** variant appears on every third Endless circuit. Watch for its violet warning and alternating short and long beats. Try the optional **120s** rematch for a win or extraction within active play time. Settings offers **Tight**, **Default** and **Wide** gamepad dead zones.

## Reverse Sprint and keyboard action bindings (15.0.0)

Select **Reverse** beside Sprint to link relays 3, 2 and 1 and keep a separate best time. Desktop **F** interacts or fires; **Space** dashes or shields according to view. After an Endless circuit, spend your charge on cooldown recovery or a small patch-up. Both options share one charge.

[Original sector pennants](docs/screenshots/v15-sector-pennants.jpg)

## Endless Field charge and rematch progress (14.0.0)

[Cover and clinic entrance readability](docs/screenshots/v14-cover-readability.jpg)

After clearing a circuit, open **Pause → Use charge** to reduce existing Dash and Shield cooldowns by up to two seconds. It is optional, does not stack, and does not affect health or grant points. Rematch goals show progress during a run; Signal Sweep now offers **Steady**, **Standard** and **Quick**.

## Signal Sweep and touch opacity (13.0.0)

[Distinct south-facing landmarks](docs/screenshots/v13-south-landmarks.jpg)

Find **Signal sweep** in Field controls. Catch the amber signal before it moves to another port. Each practice round lasts 20 seconds; your streak and accuracy stay on that screen. Signal Memory now supports **1–4** for anchors and **R** for show/replay. Touch Settings can dim just the idle button fill without dimming text or cooldowns.

## Relay splits, keyboard scope and Memory pace (12.0.0)

[Street-level relay markings](docs/screenshots/v12-relay-inlays.jpg) · [Signal Memory pace selector](docs/screenshots/v12-memory-pace.jpg)

Relay Sprint shows your time at each completed relay and a breakdown on the results screen. Desktop **Q** toggles overhead and combat view; right-mouse hold still works. Signal Memory offers **Slow**, **Normal** and **Fast** playback with no change to your saved runs.

## Sprint medals, WASD and reticle contrast (11.0.0)

[High-contrast reticle comparison](docs/screenshots/v11-reticle-ink.jpg) · [Overhead roof and cover marking comparison](docs/screenshots/v11-roof-markings.jpg)

**Relay Sprint** keeps one local personal best per sector. Finish before timeout for Bronze, in 14 seconds or less for Silver, or in 8 seconds or less for Gold. Regular ranked scores stay separate. **WASD** moves overhead alongside mouse, touch and controller. Choose **Classic**, **Aqua** or **Lime** ink in Settings for the Etched, Bold or Ring sight.

## Relay Sprint, touch sizes and history filters (10.0.0)
[Before and after: four arena landmarks](docs/screenshots/v10-landmarks.jpg) · [Large right-handed and compact left-handed touch targets](docs/screenshots/v10-touch-sizes.jpg)

Select **Sprint • 30s** beside Deploy to race through three relays. It uses the same arena and movement, without enemies or ranked records. Choose **Compact**, **Default** or **Large** touch controls in Settings, with either handed layout. **Recent runs** now filters by result and sector.

## Controller menus and Signal Memory (9.0.0)
[Before and after: four sector skylines](docs/screenshots/v9-sky-lines.jpg)

The D-pad moves menu focus, A selects, and B goes back. Open **Field controls → Signal memory** for an untimed five-round practice drill that does not touch mission scores or history. Settings now remember cue volume and length; **Mute sound cues** still overrides both.

## Gamepad, recent runs and sound cues (8.0.0)
[Route markers and arena landmarks](docs/screenshots/v8-route-marks.jpg)

A gamepad can control a live match: left stick moves, right stick looks, LB switches views, RB fires or interacts, the south button dashes or shields, and Start pauses. Menus also support a controller as of 9.0.0. **Recent runs** on the title screen saves the last eight ended runs on that installation, separately from best scores. **Mute sound cues** in Settings switches off the four original synthesized feedback sounds.

## Rematch goals and med-station cues (7.0.0)
[Med station ready vs. recharging](docs/screenshots/v7-med-station-cooldown.jpg) · [Camera response settings](docs/screenshots/v7-camera-response.jpg)

After a run, choose one optional rematch goal: **Link 2 relays**, **3 takedowns**, or **Beat your last score**. The arena, survivor and difficulty stay the same. The goal does not change scoring.

**Steady** camera response softens vertical look and **Sweep** makes horizontal turning quicker. **Direct** is the unchanged default; **Invert Y** is separate. At 30 HP or less, the HUD points out the closest available med station or shows a cooldown. A plus marks a ready station; a minus means it is recharging.

## Field training and accessibility (6.0.0)
[Relay Drill screenshot](docs/screenshots/v6-relay-drill.jpg) · [Reticle settings screenshot](docs/screenshots/v6-reticle-settings.jpg)

Open **Relay Drill** from the survivor picker to practice planning overhead, changing views and clearing a target. It’s replayable and doesn’t affect mission records. **Settings → Reticle** offers Etched, Bold and Ring sights; **Reduced Motion** calms decorative animation while leaving input timing unchanged.

<details>
<summary>Earlier gameplay recordings (2.1.0–17.0.0)</summary>

## Earlier gameplay: Daily Sprint (17.0.0)

[![Daily Sprint result shows the selected UTC date and local route](docs/screenshots/viewbreak-17.0.0-daily-sprint.jpg)](docs/video/viewbreak-17.0.0-daily-sprint.mp4)

[Watch the 11-second Daily Sprint excerpt](docs/video/viewbreak-17.0.0-daily-sprint.mp4). The December 12 UTC route is a forward Sprint in the Rift; scripted touch movement clears it in 6.367 seconds. Recorded in Linux Godot, not a human or native-device result.

## Earlier gameplay: a Pulse circuit (16.0.0)

[![Pulse interceptor in the first-person view](docs/screenshots/viewbreak-16.0.0-pulse-circuit.jpg)](docs/video/viewbreak-16.0.0-pulse-circuit.mp4)

[Watch the 14-second Pulse excerpt](docs/video/viewbreak-16.0.0-pulse-circuit.mp4). The Linux run stages the third Endless circuit, shows the Pulse warning and a real 12-HP hit without resetting the player or clock, then extracts. Not a native device recording.

## Earlier gameplay: Reverse Relay Sprint (15.0.0)

[![Reverse route result with split times for relays 3, 2 and 1](docs/screenshots/viewbreak-15.0.0-reverse-sprint.jpg)](docs/video/viewbreak-15.0.0-reverse-sprint.mp4)

[Watch the 14-second Reverse Sprint excerpt](docs/video/viewbreak-15.0.0-reverse-sprint.mp4). Scripted touch drag finishes in 10.367 seconds, with three reverse splits and a separate local personal best. Linux Godot capture, not a human time.

## Earlier gameplay: an Endless Field charge (14.0.0)

[![Endless pause menu with the Field charge choice](docs/screenshots/viewbreak-14.0.0-field-charge.jpg)](docs/video/viewbreak-14.0.0-field-charge.mp4)

[Watch the 15-second Field charge excerpt](docs/video/viewbreak-14.0.0-field-charge.mp4). The staged Linux run clears a circuit, uses the real pause-menu charge to subtract two seconds from both cooldowns, then extracts. Not native-device footage.

## Earlier practice footage: Signal Sweep (13.0.0)

[![Signal Sweep in progress and its practice-only results](docs/screenshots/viewbreak-13.0.0-signal-sweep.jpg)](docs/video/viewbreak-13.0.0-signal-sweep.mp4)

[Watch a full 20-second Signal Sweep round](docs/video/viewbreak-13.0.0-signal-sweep.mp4). The Linux recording uses scripted clicks to demonstrate the moving amber port, streaks and the result. It is not a human score or native device footage.

## Earlier gameplay: a three-relay split (12.0.0)

[![Relay Sprint results with three split times](docs/screenshots/viewbreak-12.0.0-relay-splits.jpg)](docs/video/viewbreak-12.0.0-relay-splits.mp4)

[Watch the 10-second split-timing excerpt](docs/video/viewbreak-12.0.0-relay-splits.mp4): scripted touch completed each relay at 1.017, 3.817 and 6.350 seconds. The final split matches the local best exactly. Recorded in Linux Godot, not a human time or phone test.

## Earlier gameplay: a saved Gold Sprint (11.0.0)

[![Relay Sprint result with Gold and a saved personal best](docs/screenshots/viewbreak-11.0.0-sprint-gold.jpg)](docs/video/viewbreak-11.0.0-sprint-gold.mp4)

[Watch the 10-second Gold Sprint excerpt](docs/video/viewbreak-11.0.0-sprint-gold.mp4): scripted touch movement completed all three relays in 6.350 seconds and saved a local best. Recorded in Linux Godot, not a human record or native phone footage.

## Earlier gameplay: a Relay Sprint (10.0.0)

[![Relay Sprint timer and result from the running game](docs/screenshots/viewbreak-10.0.0-relay-sprint.jpg)](docs/video/viewbreak-10.0.0-relay-sprint.mp4)

[Watch the 10-second Relay Sprint excerpt](docs/video/viewbreak-10.0.0-relay-sprint.mp4). A scripted touch drag links all three on Floodline in 6.35 seconds without teleporting the survivor. Recorded in Linux Godot, not native Android or Windows.

## Earlier practice footage: Signal Memory (9.0.0)

[![Signal Memory highlights a numbered anchor, then confirms a correct round](docs/screenshots/viewbreak-9.0.0-signal-memory.jpg)](docs/video/viewbreak-9.0.0-signal-memory.mp4)

[Watch the 9-second exercise](docs/video/viewbreak-9.0.0-signal-memory.mp4): use a three-anchor sequence and see the next round add a fourth. Recorded in Linux Godot with scripted UI input.

## Earlier gameplay: from the arena to Recent runs (8.0.0)

[![First-person view and the local Recent runs screen](docs/screenshots/viewbreak-8.0.0-run-history.jpg)](docs/video/viewbreak-8.0.0-run-history.mp4)

[Watch the 16-second gameplay excerpt with the new sound cues](docs/video/viewbreak-8.0.0-run-history.mp4): switch cameras in the same run, clear and extract, then find the result in Recent runs. Recorded in Linux Godot with staged health and an interceptor. Not native Android or Windows footage.

## Earlier gameplay: from extraction to rematch (7.0.0)

[![First-person view and the after-action rematch menu](docs/screenshots/viewbreak-7.0.0-rematch.jpg)](docs/video/viewbreak-7.0.0-rematch.mp4)

[Watch the 14-second gameplay excerpt](docs/video/viewbreak-7.0.0-rematch.mp4): switch views with the same health and clock, extract, and choose a two-relay rematch. Captured in Linux Godot with staged health and an interceptor to keep the clip short. Not native Android or Windows footage.

## Earlier gameplay: a single Endless run (6.0.0)

[![Viewbreak 6.0.0 shifts from overhead into combat](docs/screenshots/viewbreak-6.0.0-endless.jpg)](docs/video/viewbreak-6.0.0-endless.mp4)

[Watch the 13-second gameplay excerpt](docs/video/viewbreak-6.0.0-endless.mp4): switch views without resetting the clock or health, clear a circuit, then pause to extract. Captured in Linux Godot with a staged interceptor and scripted controls. Not native Android or Windows footage.

## Earlier gameplay videos (2.1.0)

[![Preview of switching from overhead to combat on Floodline](docs/video/viewbreak-2.1-camera-switch.webp)](docs/video/viewbreak-2.1-camera-switch.mp4)

- [Floodline: overhead navigation, first-person fire and third-person Shield](docs/video/viewbreak-2.1-camera-switch.mp4)
- [Signal Fault: guardian visibility, Close View, Shield and camera recovery](docs/video/viewbreak-2.1-sector-combat.mp4)

Recorded in Godot on Linux using the touch layout and scripted gameplay input. Not a phone or Windows device recording.

</details>

## Endless circuits (5.0.0)

![Endless circuit 2 in the real Linux touch HUD](docs/screenshots/v5-endless-hud.jpg)

Select **Format: Endless** to keep the same arena, health, score and clock across repeated relay circuits. Each cleared interceptor restores up to 8 health. Continue into the next circuit or use **Pause → Extract** after clearing one. Endless keeps a separate best score for each sector and difficulty, and does not change Mission ranks.

## Difficulty selection (4.0.0)

![Surge selected in the real Linux Godot touch layout](docs/screenshots/v4-surge-picker.jpg)

## Sector selection (3.0.0)

![Actual v3 sector selection running in Linux Godot at a wide touch layout](docs/screenshots/v3-sector-picker.jpg)

## Screenshots (2.1.0)

| Overhead navigation | First-person scope | Third-person combat |
| --- | --- | --- |
| ![Floodline viewed overhead](docs/screenshots/overhead.png) | ![Etched first-person sight against a Cinder Clinic enemy](docs/screenshots/scope.png) | ![New courier and compact aim marker at Floodline](docs/screenshots/third-person.png) |

[Character picker](docs/screenshots/character-picker.png) · [Map picker](docs/screenshots/map-picker.png) · [Camera settings](docs/screenshots/combat-camera-settings.png) · [Fire and Shield comparison](docs/screenshots/combat-2.1.jpg) · [Third-person survivor lineup](docs/screenshots/third-person-roster-2.1.jpg)

These are historical Linux Godot captures from 2.1.0. They do not show the current picker, HUD or arena details.

## How a mission works

Choose a survivor and a sector, then **Deploy**. **Standard** retains the original scoring and ranks, **Scout** eases enemy damage and crowd pressure, and **Surge** increases both. Each mode saves separate best scores. The after-action screen reports shots, accuracy, takedowns and camera switches, with a shortcut back to sector selection. **Daily dispatch** previews a rotating offline pairing; **Practice weakest** finds the sector with your lowest recorded score without replacing your survivor. Each sector shows the current best and next rank. Link three amber relays in
overhead view. When the last relay connects, defeat the interceptor to complete
the mission. Regular defeats are worth 100 points with a quick-chain bonus;
the interceptor is worth 1,600. Try for Bronze (500), Silver (1,200) or Gold
(2,400), and beat your saved high score for each sector. The hazard level rises
as time passes. An amber enemy ring tells you an attack is coming.

A short dispatch story connects the four rescue missions. Play sectors in
any order, or switch off the story in Settings. No narrative prompt blocks a
route, combat, or deployment.

| Action | Android | Windows |
| --- | --- | --- |
| Move overhead | Drag anywhere on the field; lift to stop | Move the cursor |
| Switch to combat view | Tap **Scope**; tap **Overhead** to leave | Hold right-click, release to leave |
| Aim / fire | Swipe to aim; tap the field to fire | Move to aim; left-click to shoot |
| Dash / shield | Tap **Dash** overhead or **Shield** in scope | Middle-click |
| Heal | Step over a teal med station when hurt | Left-click a nearby station with a clear path |
| Pause | Tap **Pause** in either view or use Android Back | Escape, Mouse Back, or **Pause** in overhead |

Settings include a **Combat camera** choice: **First person** (default) or
**Third person** (over the shoulder). The choice persists and can be changed
from Pause. Cover may briefly bring the third-person view to eye level to
avoid clipping, without changing aim or firing position. Settings also include
left-handed buttons, aim and movement sensitivity, reduced flashes, graphics
profile and optional story. In play, meters show Shield uptime/recharge, Dash cooldown and the remaining time to extend a scoring chain.

## Four sectors, ten survivors

| Sector | Route and threat |
| --- | --- |
| **Floodline** | Buses and crosswalks run beneath the sunset suspension bridge; four-legged security drones hold long lanes. |
| **Falling Signal** | A rocket and paired radar dishes mark the twilight service lanes; raiders fire fast plasma. |
| **Cinder Clinic** | Daylight triage tents, cream buses and patient cordons form tight turns; hulking ward creatures rush close. |
| **Signal Fault** | A crimson crystal ring and faceted monoliths frame the vault; guardians punish close approaches. |

Ten selectable survivors and four enemy factions use original low-poly models
with compatible shared animation. The survivors have different appearances and
backstories, not different stats.

## Development and testing

This is an **overnight experiment checkpoint**, not a claim of a public binary release. Android export
uses a separate application ID, `com.tahashiburrahman.viewbreak`. The game is
offline and has no audio or internet permission. Open `project.godot` in
Godot 4.7.2 with the Compatibility renderer and matching export templates.

```sh
godot --headless --path . --editor --import --quit
godot --headless --path . -- --smoke-test
godot --headless --fixed-fps 60 --path . --script tests/overnight_stress.gd -- --soak
godot --headless --path . --script tests/dispatch_qa.gd -- --touch-ui
godot --headless --path . --script tests/camera_qa.gd -- --touch-ui
godot --headless --path . --script tests/viewbreak_touch_qa.gd -- --touch-ui
godot --headless --path . --script tests/viewbreak_touch_qa.gd -- --touch-ui --wide
godot --headless --path . --script tests/faction_hit_qa.gd -- --touch-ui
godot --headless --path . --script tests/map_route_qa.gd
godot --headless --fixed-fps 60 --path . --script tests/relay_drive_qa.gd -- --touch-ui
```

The first-person safety and target previews use the game simulation. Touch UI
and captures on Linux do not substitute for an Android hardware test.

| Source | Responsibility |
| --- | --- |
| `game.gd` | Shared world, camera transitions, missions, enemies, scoring and touch/mouse |
| `interface.gd`, `selection.gd`, `loading_screen.gd` | Title, loadout, HUD, optional dispatch text, settings |
| `viewbreak_arenas.gd`, `district.gd` | Sector geometry, collision and pathfinding |
| `roster.gd`, `models.gd`, `assets/viewbreak/models/` | Rig adapters, poses, original visible models and props |
| `assets/viewbreak/ui/`, `assets/viewbreak/dispatch_story.json` | Original visual assets and dispatch story data |
| `tests/`, `tools/` | Regression fixtures, real rendered captures, reproducible model/graphic generation |

See [development status](DEVELOPMENT_STATUS.md), [test evidence](TEST_REPORT.md),
[3D integration](docs/ASSETS-3D.md), and [dispatch notes](docs/DISPATCH-STORY.md).


See [AGENTS.md](AGENTS.md) and the [development playbook](SKILLS.md) for repeatable build, asset and QA workflows.
