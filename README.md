# Viewbreak 2.0 · Development

![Viewbreak title screen running in Godot](docs/screenshots/title.png)

**Plan from above. Fight at street level.** Scout from above, switch to first person to
fight, then drop back overhead to escape. Both cameras share the same survivor,
health, arena and enemies. An offline, single-player Godot arcade game.

## Development checkpoint

This branch is for review before merging. The first APK and EXE contain the new courier, several modular props, four arena illustrations, and new relay missions. The complete roster and arena asset replacements and optional mission stories are still in development. No 2.0 release has been published. Android and Windows have not been run on their target devices.

| Overhead navigation | First-person scope |
| --- | --- |
| ![Digital District overhead in Godot](docs/screenshots/overhead.png) | ![Digital District scope in Godot](docs/screenshots/scope.png) |

Screenshots show the actual game rendered in Linux Godot, not Android hardware.

## Play

**Play → Survivor → Map → Deploy.** Go for Bronze (500), Silver (1,200) or Gold
(2,400). Defeating an enemy earns 100 points; quick consecutive defeats earn
bonus points. The hazard level rises over time. A warm ring warns that an enemy
is about to attack. Your best score for each arena is saved locally once the run ends.

| Action | Android | Desktop |
| --- | --- | --- |
| Move overhead | Drag from anywhere on the playfield, then lift to stop | Move the cursor |
| Switch to first person | Tap **Scope**; tap **Overhead** to leave | Hold right-click, release to leave |
| Aim and fire | Swipe to aim; short-tap the field to shoot | Move to aim; left-click to shoot |
| Dash / Shield | Tap **Dash** overhead or **Shield** in scope | Middle-click |
| Heal | Step over a mint med station when hurt | Left-click a nearby station with a clear path |
| Pause | Tap **Pause** in either view | Escape, Mouse Back, or **Pause** in overhead |

Android's action cluster can be switched to the left in Settings. Settings also
include aim/movement sensitivity, reduced flashes and a performance profile.
No internet permission or audio required.

## Arenas

| Map | Challenge |
| --- | --- |
| The Digital District | Security robots hold industrial streets with energy bolts. |
| Kepler Outpost | Alien raiders fire faster plasma across research facilities. |
| Quarantine Ward | Fast melee swarms use tight triage lanes. |
| Hollow Rift | Tough melee monsters guard an old vault. |

The ten selectable survivors retain distinct appearances and stories. They use
the same combat stats. Map selection is independent of survivor selection.

## Build and QA

Open `project.godot` in **Godot 4.7.2** with matching export templates. This
project uses the Compatibility renderer and procedural 3D worlds/models.
Run the original desktop smoke check with:

```sh
godot --headless --path . -- --smoke-test
godot --path . -- --touch-ui
```

The second command previews the Android HUD on a desktop; it is not a physical
phone test. With Android SDK, Java, templates and an appropriate signing key
configured in Godot, export using the Android preset:

```sh
mkdir -p Builds/Android
godot --headless --path . --export-debug Android Builds/Android/Viewbreak.apk
```

A debug APK is for testing, not a store-ready release. See
[development status](DEVELOPMENT_STATUS.md) for limitations. The previous source checkpoint remains available under its original tag.

| Source | Responsibility |
| --- | --- |
| `game.gd` | Shared simulation, camera transitions, combat, touch and mouse input |
| `interface.gd`, `selection.gd` | Title, loadout, touch HUD, overlays and settings |
| `district.gd`, `sectors.gd` | Arena geometry, collision, navigation and spawn points |
| `survivor_base.gd`, `survivor_gear.gd`, `roster.gd`, `models.gd` | Original roster design, enemy models and animation |
