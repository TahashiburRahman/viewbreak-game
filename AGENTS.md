# Viewbreak repository guide

## Scope
- This is the offline **Godot** edition. Use Godot 4.7.2 and GDScript. Keep work on `development/viewbreak-2.0` until the maintainer asks to merge or release. Do not recreate the discarded Unreal branch.
- Keep the three views in one 3D simulation. A camera change is presentation only: it must not reset position, health, score, the run clock, active threats or the firing origin.
- Android touch must reach play, settings, pause, and restart without a keyboard. Preserve the desktop mouse flow and the player's combat camera choice.

## Before handing off a build
1. Test the real game entry point, 4 arenas, 10 survivors and 4 enemies, then run camera, dispatch, faction, route and repeated-switch tests. Exercise close range and actual cover, reversals away from colliders, pause/resume, defeat and restart. Review playable shots at phone scale.
2. Build the Android APK and standalone Windows EXE from the same frozen source. Verify app ID, version, signing/alignment and the embedded game pack. Do not put signing keys, generated caches or old binaries in Git.
3. Update README, CHANGELOG.md and TEST_REPORT.md. Label native runtime, synthetic touch, headless and rendered desktop results separately. Record real footage or say it was not captured. Do not call a package tested on a target device until actually run there.

See [SKILLS.md](SKILLS.md) for the repeatable asset, capture and QA workflow.
