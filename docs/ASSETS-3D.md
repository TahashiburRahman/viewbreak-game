# Viewbreak / Dispatch Geometry

Original low-poly courier and three fictional municipal transit props, authored in Blender using the reproducible `build.py`, without textures, external assets, rig plugins or redrawn copyrighted designs. Render direction: ink + slate as the neutral base, teal antenna and visor signal, amber helmet and upper pack readable from overhead. Geometry is faceted, with directional bevels and broad color zones. Prop functions read by both shape and color (low barrier, tall relay, squat crate).

| Package | Triangles | Mesh surfaces | Intended use |
| --- | ---: | ---: | --- |
| courier.glb | 1,560 | 8 | First courier only; the existing gameplay animation rotates the compatible rigid part pivots |
| transit_barrier.glb | 500 | 1 | Raised scan line, static decoration or designated cover |
| signal_relay.glb | 440 | 1 | Arrival/wayfinding landmark |
| power_crate.glb | 484 | 1 | Low modular landmark or existing crate's visual stand-in |

Godot coordinates are meters, Y up, –Z forward. All origins are centered horizontally, at floor height. Use existing collision/nav code; the assets contain no collision objects. Suggested conservative cover box envelopes where required: barrier 2.48 × .97 × .72; crate 1.17 × .81 × .92; relay .94 × 1.82 × .77. Do not silently add colliders to decorative assets; use the map designer's explicit placement and intended line of sight.

## Integration
- Import GLBs using normal Godot 4.7 settings; all ten survivor slots are integrated via `Roster.character()`.
- Unwrap imported courier scene's wrapper: detach its `Courier` child, free the wrapper. Direct child `Body` contains `Head`, `ArmL`, `ArmR`, `LegL`, `LegR`.
- Rename `LegR/Shin2` to `Shin` in the detached model; Godot makes scene-global duplicate glTF nodes unique at import. Head pivot Y=1.46; the original shoulder/hip pivots are maintained.
- Attach the existing fictional gameplay prop to `ArmR` at the `Grip` marker’s position, already matching the old attachment coordinates. Skip `Gear.dress` for index 0 to avoid duplicate courier kit; preserve authored height and `idle_pose` metadata.
- Apply one shared `StandardMaterial3D` with `vertex_color_use_as_albedo=true`, white albedo and roughness .82 to these models' MeshInstance3Ds. Godot imports the COLOR_0 arrays but does not automatically opt into using them for albedo on this asset. Do not apply this override to the existing ArmR gameplay prop.
- This asset changes the visible overhead/roster courier, not the separate first-person hands rig. Match hands/jacket in the next pass; keep camera and gameplay unchanged.
- Build at any time with `blender -b -t 1 -P tools/assets/build.py`. QA uses Godot 4.7.2 GLB import, checks expected pivots/hierarchy with the documented shim, asserts color buffers and instantiates all 4 scenes. No phone frame-rate or gameplay screenshot verified from the standalone asset lane.

## Full survivor and faction expansion

Regenerate the expanded 13 meshes with `blender -b -t 1 -P tools/assets/build_roster.py`. This script is standalone. The courier + 9 others are a complete 10-slot survivor replacement art set. The distinctive proportions, clothing patterns and equipment silhouettes are authored in geometry: scout sensor/braid, hauler's broad bedroll, surveyor brim, runner goggles and waist pack, medic drape and trauma kit, builder hard shell/toolbelt, marine rubber gauntlets and deck stripe, radio relay mast, and polar rescue rope and hood.

All four factions now have their own silhouettes and shapes: broad horizontal robot visor and radiator fins, slim high-headed alien with raised vanes, scrappy asymmetrically wrapped zombie with fever eyes, and wide stone-like rift monster with crown spikes and chalk fingertips. These are fictional game roles, not real equipment designs.

- New survivor model scene's visible root is `Courier`; all 4 new enemies use `Faction`; unwrap the exported scene before handing it to Models.animate().
- For the 13 expanded imports the right shin is explicitly `LegR/ShinR`; rename that to `Shin` (the first courier uses `Shin2`). Visual shaders should use the GLB's vertex color buffer explicitly as documented above.
- Survivors use 1,236–1,676 triangles each; enemies 752–1,060 triangles each. Each full rig has eight mesh instances, one vertex-colored palette/material surface per rigid part. First-person hands/weapon are separate source assets and remain subject to their own art pass.
- Godot 4.7.2 isolated QA: imported and instantiated 14/14 distinct assets; verified rigid-part paths and color buffers; invoked every runtime animation style (idle, walk, run, turn, aim, fire, dash and defeat) on each asset. These are animation/scene smoke checks, not claims about rendering in the finished game or Android performance.
- `render_roster.py` deliberately re-imports the exported GLBs into Blender and renders previews. These are model renders, not in-game screenshots.
