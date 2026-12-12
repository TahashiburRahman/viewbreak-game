# Viewbreak: project brief

Viewbreak is a new game built around the previous prototype's camera-switching core. Keep one shared 3D world and one live simulation during overhead navigation and first-person action. Rebrand the active project across both platforms, not only the launcher.

## New work

- Native Android touch controls and a distinct app ID (`com.tahashiburrahman.viewbreak`); Windows retains mouse controls and ships as a standalone EXE with the game data embedded.
- A consistent original identity: courier signposting, amber route cues, teal scope cues, and high-contrast UI. Apply across title, selection, loading, HUD, results, icon, screenshots and repository preview.
- Original low-poly courier and modular 3D arena props first. Check silhouettes, play visibility, collisions and material cost from both camera angles. Add new art to each of the four arenas by its own visual theme, not by stretching one layout.
- Share actual game captures separately from design artwork and asset renders. Keep the earlier release tag and Git history intact; do not imply the old build is the new game.

## Verification gates

- Run all selectable arenas, scope transitions, damage, pause/resume and restart. Check touch cancellation and Android Back in an appropriately sized viewport.
- Inspect the running game visually from both cameras. Verify signed Android package metadata and run the packaged build on Android if a device is available. Verify Windows PE and its embedded pack; report Windows runtime separately.
- Do not replace downloads before the redesigned artifacts exist and their limits are documented. Update active documentation, brand assets and links to match what ships.

Public repo renamed to `viewbreak-game`; redesign assets and candidate builds are being prepared separately.
