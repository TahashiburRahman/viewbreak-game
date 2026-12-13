# Viewbreak: developer and AI handoff

Start with the [README](README.md), [changelog](CHANGELOG.md), and [development skills](SKILLS.md); read only the relevant source. Use the tagged commit, build hashes, and test receipts rather than older summaries.

## Public release

[Viewbreak 25.0.0](https://github.com/TahashiburRahman/viewbreak-game/releases/tag/v25.0.0) is the current public playtest: signed ARM64 Android APK and Windows x64 ZIP containing `Viewbreak.exe`. Preserve the current tag, the earlier `v25` playtest, all public binaries, and [checksums](docs/BUILD-SHA256SUMS.txt). Source-only follow-ups on main do not replace a published build. There is no store or browser build listed.

**Viewbreak** is an original offline 3D survival game built by [Tahashibur Rahman](https://github.com/TahashiburRahman), a web developer, with AI assistance. Scout overhead, then enter the same live run at street level. The public version has ten couriers and four arenas.

## Project layout

- `scenes/main.tscn`: Godot entry scene; keep `project.godot` at the root.
- `scripts/gameplay/`: world simulation, district navigation, arena visuals and sprint ghost.
- `scripts/characters/`: roster, models, animation and survivor gear.
- `scripts/ui/`: menus, HUD, loading and selection. `scripts/practice/` contains practice drills.
- `scripts/systems/`: audio, run history and Sprint records. Art stays under `assets/`; QA and tools stay in `tests/` and `tools/`.
- Move a script's `.uid` with it. Update all `res://` references and run a clean engine import before testing.


## Scope
- This is the offline **Godot** edition. Use Godot 4.7.2 and GDScript. Keep work on `development/viewbreak-2.0` until the maintainer asks to merge or release. Do not recreate the discarded Unreal branch.
- Keep the three views in one 3D simulation. A camera change is presentation only: it must not reset position, health, score, the run clock, active threats or the firing origin.
- Android touch must reach play, settings, pause, and restart without a keyboard. Preserve the desktop mouse flow and the player's combat camera choice.

## Before handing off a build
1. Test the real game entry point, 4 arenas, 10 survivors and 4 enemies, then run camera, dispatch, faction, route and repeated-switch tests. Exercise close range and actual cover, reversals away from colliders, pause/resume, defeat and restart. Review playable shots at phone scale.
2. Build the Android APK and standalone Windows EXE from the same frozen source. Verify app ID, version, signing/alignment and the embedded game pack. Do not put signing keys, generated caches or old binaries in Git.
3. Update README, CHANGELOG.md and TEST_REPORT.md. Label native runtime, synthetic touch, headless and rendered desktop results separately. Record real footage or say it was not captured. Do not call a package tested on a target device until actually run there.

See [SKILLS.md](SKILLS.md) for the repeatable asset, capture and QA workflow.
