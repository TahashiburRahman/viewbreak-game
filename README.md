# Viewbreak 2.0 · Development

![Viewbreak title screen rendered in Godot](docs/screenshots/title.png)

**Find the route from above. Fight it at street level.** An offline Godot
arcade game for Android and Windows. Scout each sector from overhead, then
switch to first- or third-person combat when it's time to fight. All views share one world,
including your position, health, enemies and objectives.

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
| **Floodline** | Divided flood channels and tall viaduct lines; security units hold long lanes. |
| **Falling Signal** | Radar-array crossings and fast-fired plasma; read lanes before committing. |
| **Cinder Clinic** | Triage alleys and patient cordons; fast melee swarms punish tight turns. |
| **Signal Fault** | Prism-cracked service passages and open vault approaches; use distance against its heavy faction. |

Ten selectable survivors and four enemy factions use original low-poly models
with compatible shared animation. The survivors have different appearances and
backstories, not different stats.

## Screenshots

| Overhead navigation | First person | Third person |
| --- | --- | --- |
| ![Floodline, overhead](docs/screenshots/overhead.png) | ![Floodline, first person](docs/screenshots/scope.png) | ![Floodline, over the shoulder](docs/screenshots/third-person.png) |

Actual Godot gameplay from a desktop touch-sized viewport. A new Astra enemy and environment art pass is underway. No public release or merge yet.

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
