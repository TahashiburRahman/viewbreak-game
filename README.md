# Viewbreak 25.0.0

Built by [**Tahashibur Rahman**](https://github.com/TahashiburRahman), a web developer, with AI assistance.

**Plan from above. Fight at street level.** Viewbreak is an offline survival game built in Godot 4.7.2. Switch between overhead, first-person and third-person views without resetting your survivor, enemies, position, health, clock or objectives.

[Downloads](#download-and-play) · [Screenshots](#v25-screenshots) · [Controls](#controls) · [Build from source](#build-run-and-test) · [Changelog](CHANGELOG.md)

## Download and play

| Platform | Download | How to play |
| --- | --- | --- |
| Android (ARM64) | [Signed APK](https://github.com/TahashiburRahman/viewbreak-game/releases/download/v25.0.0/Viewbreak-25.0.0-Android.apk) | Download and install on your Android device. |
| Windows (x64) | [ZIP containing Viewbreak.exe](https://github.com/TahashiburRahman/viewbreak-game/releases/download/v25.0.0/Viewbreak-25.0.0-Windows-x64.zip) | Extract the ZIP, then run `Viewbreak.exe`. |

[Release notes](https://github.com/TahashiburRahman/viewbreak-game/releases/tag/v25.0.0) · [SHA-256 checksums](docs/BUILD-SHA256SUMS.txt)

## Play

Choose one of ten couriers, a sector and a difficulty. Link three relays, then defeat the sector interceptor. Mission is the standard run; Endless adds escalating circuits, optional extraction and one-use circuit rewards. Standard, Scout and Surge have separate records; Surge includes the Skimmer. Relay Sprint is a 30-second fixed route with Original, Reverse and UTC Daily variants. Regular Sprint retries support split comparison, the previous-attempt ghost and a no-guide practice option. The local Sprint times screen compares Original and Reverse records. Start with Relay Drill or use Signal Memory and Signal Sweep in Field controls.

| Sector | Arena | Threats |
|---|---|---|
| Digital District | Floodline | Security robots |
| Kepler Outpost | Falling Signal | Alien raiders |
| Quarantine Ward | Cinder Clinic | Zombies |
| Hollow Rift | Signal Fault | Rift guardians |

## Controls

- **Keyboard and mouse:** WASD or pointer movement overhead. Hold right-click or tap Q to enter the selected combat view; aim with the mouse and use left-click or F to act. Space or middle-click uses Dash or Shield. Scroll to zoom, G marks or clears your waypoint, Esc pauses.
- **Touch:** drag to move overhead, tap Scope to switch, then swipe to aim and tap the field to fire. Dash or Shield depends on the view. Change touch size, opacity and handedness in Settings.
- **Controller:** left stick moves, right stick aims, LB switches view and RB acts. D-pad/A/B navigate menus; Start pauses. Pause → Controls opens reference without resuming.

## What changed overnight

- **v3–v22:** dispatch and local records, difficulty and Endless circuits, movement/controller and touch improvements, practice boards, Sprint routes and training comparisons, waypoint, save protection, optional ready/relay cues, clearer indicators and venue artwork.
- **v23–v25:** graphics and UI only: sharper relay silhouettes, larger HUD text, reduced visual effects, readable loading panels, shorter-screen Settings, optional touch presentation cap, Clinic roof silhouettes, and clearer courier rim lighting and cooldown readouts. No new modes, enemies, weapons or arenas were added in these three polish cycles.

## v25 screenshots

![Cinder Clinic roof details from overhead and street-level views](docs/screenshots/v25-clinic-roof-final.jpg)

![Courier comparison: original paint on the left and v25 rim lighting on the right](docs/screenshots/v25-courier-rim-final.jpg)

### All four arena bosses

![In-game screenshots of Signal Warden, Kepler Interceptor, Cordon Breaker, and Vault Colossus](docs/screenshots/v25-all-bosses.jpg)

Top left to bottom right: Signal Warden (Floodline), Kepler Interceptor (Falling Signal), Cordon Breaker (Cinder Clinic), and Vault Colossus (Signal Fault).

Captured in Linux Godot with scripted inputs.

[Loading and runtime coverage](TEST_REPORT.md) · [Overnight record](OVERNIGHT_LOG.md) · [Full changelog](CHANGELOG.md) · [Project brief](docs/PROJECT-BRIEF.md)

## Source layout

Open `scenes/main.tscn` to inspect the entry scene. Game code lives under `scripts/`, with separate gameplay, characters, UI, practice, and systems folders. See [AGENTS.md](AGENTS.md) and [SKILLS.md](SKILLS.md) for the source map and test commands.

## Build, run and test

Open project.godot in Godot 4.7.2 and press F5, or run `godot --path .`. Install matching export templates, and configure the Android SDK and your own signing key for local release builds.

```sh
godot --headless --path . -- --smoke-test
godot --headless --path . --export-release "Android" /absolute/path/Viewbreak-25.0.0-Android.apk
godot --headless --path . --export-release "Windows Desktop" /absolute/path/Viewbreak.exe
```

Release tag: `v25.0.0`. Android build: `250001`. The exact game data inside both current downloads was tested in Linux Godot. Native Android and Windows launches, and on-device Android upgrades, were not tested.
