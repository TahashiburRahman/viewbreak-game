# Viewbreak Game

**Plan from above. Fight at street level.**

Viewbreak is a Godot survival game built around one idea: switch from overhead navigation to first-person action in the same live 3D arena. The player, enemies, health and clock carry across the switch.

## Development status

The redesigned **Android APK** and **standalone Windows EXE** are in development. New art and models are being integrated and tested. No redesigned build is published here yet.

The [previous desktop source checkpoint](../../tree/v0.1.6) stays available in the repository history. It is not the current Viewbreak release.

## The game

- **Overhead:** read the arena, move through cover and plan your route.
- **First person:** aim and engage without starting a separate encounter.
- **Four arenas:** Digital District, Kepler Outpost, Quarantine Ward and Hollow Rift.
- **Offline play:** no account or internet connection is required by the game.

## Build from source

Open `project.godot` in **Godot 4.7.2** and run `main.tscn`. To smoke-test this source:

```sh
godot --headless --path . -- --smoke-test
```

See the [project brief](docs/PROJECT-BRIEF.md) for the redesign scope and the checks required before replacing the downloads.
