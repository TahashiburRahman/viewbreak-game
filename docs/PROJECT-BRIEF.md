# Viewbreak 25.0.0 project brief

Viewbreak is an offline Godot 4.7.2 survival game for ARM64 Android and x64 Windows. Players scout overhead and switch into first- or third-person without changing the active world, survivor, enemies, health, timer or objective. Its four sectors are Floodline (Digital District), Falling Signal (Kepler Outpost), Cinder Clinic (Quarantine Ward), and Signal Fault (Hollow Rift).

The shipped scope includes ten selectable survivors, Mission/Endless, three difficulties, local records, Relay Sprint (Original, Reverse, Daily and No Guide), separate practice boards, responsive touch and controller options and cue/accessibility settings. Versions 23–25 extend visual clarity, lighting, HUD, loading and safe-area behavior only. Prototype gameplay from the superseded pass is not shipped.

Known limits: Linux exercises the exact game data embedded in both exports. Native Android launch/upgrade, Windows launch, physical controller behavior and device performance still need hands-on review. Forced enemy loads beyond normal gameplay are stress inputs, not target FPS claims.

Next steps: install the signed APK and launch the Windows EXE; check retained Android saves after an update, compare all arenas in overhead and combat, test controller reconnect and observe frame pacing on real hardware. Keep tests and generated cache out of release packages.
