# Viewbreak 2.1.0

**Plan from above. Fight at street level.**

![Viewbreak title menu, with the courier and launch options](docs/screenshots/title.png)

Viewbreak is an offline Godot survival game for Android and Windows. Scout from overhead, then drop into first- or third-person combat. All three views share the same survivor, enemies, position, health, and objectives.

## Review builds

| Platform | Viewbreak 2.1.0 package |
| --- | --- |
| Android (ARM64, Android 7+) | `Viewbreak-2.1.0-Android.apk` · signed test APK, build 20101 |
| Windows (x64) | `Viewbreak-2.1.0-Windows-x64.zip` · extract the single standalone `Viewbreak.exe` |

These are development builds. Downloads were sent privately for review; there is no public release download for this checkpoint. See [SHA-256 checksums](docs/BUILD-SHA256SUMS.txt), [the changelog](CHANGELOG.md) and [what was tested](TEST_REPORT.md).

## Gameplay videos

[![Preview of switching from overhead to combat on Floodline](docs/video/viewbreak-2.1-camera-switch.webp)](docs/video/viewbreak-2.1-camera-switch.mp4)

- [Floodline: overhead navigation, first-person fire and third-person Shield](docs/video/viewbreak-2.1-camera-switch.mp4)
- [Signal Fault: guardian visibility, Close View, Shield and camera recovery](docs/video/viewbreak-2.1-sector-combat.mp4)

Recorded in Godot on Linux using the touch layout and scripted gameplay input. Not a phone or Windows device recording.

## Screenshots

| Overhead navigation | First-person scope | Third-person combat |
| --- | --- | --- |
| ![Floodline viewed overhead](docs/screenshots/overhead.png) | ![Etched first-person sight against a Cinder Clinic enemy](docs/screenshots/scope.png) | ![New courier and compact aim marker at Floodline](docs/screenshots/third-person.png) |

[Character picker](docs/screenshots/character-picker.png) · [Map picker](docs/screenshots/map-picker.png) · [Camera settings](docs/screenshots/combat-camera-settings.png) · [Fire and Shield comparison](docs/screenshots/combat-2.1.jpg) · [Third-person survivor lineup](docs/screenshots/third-person-roster-2.1.jpg)

The Linux captures include the actual Godot UI; the unchanged picker screens and overhead shot are from the early 2.1 checkpoint. The combat scope and animation shots and both clips are from the packaged 20101 runtime.

## How a mission works

Choose a survivor and a sector, then **Deploy**. Link three amber relays in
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
profile and optional story.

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

This is a **development-branch candidate**, not a public release. Android export
uses a separate application ID, `com.tahashiburrahman.viewbreak`. The game is
offline and has no audio or internet permission. Open `project.godot` in
Godot 4.7.2 with the Compatibility renderer and matching export templates.

```sh
godot --headless --path . --editor --import --quit
godot --headless --path . -- --smoke-test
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
