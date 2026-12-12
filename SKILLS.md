# Viewbreak development playbook

## Art and camera
- Start with gameplay-scale references, not only the character picker. Compare matched first-, third-person and overhead views with the same arena, lighting and target distance. Check that shoulders and kit do not hide the target or reticle. Use clearly different silhouettes and value contrast so faction identity does not depend on color alone.
- Preserve documented named GLB joints and vertex-color material import. Run pose, grip direction and faction hit tests after an export. Keep weakpoints visually readable and never silently make decorative plates collide.
- Ship the least expensive change that fixes the observed problem. Avoid adding geometry that does not read at phone scale. Ground characters with a small contact cue and use actual target-device frame pacing to tune budgets.

## Android input and map test
- Treat touch ownership, cancellation, focus reset, safe areas and resume as gameplay tests. Verify both standard and wide landscape layouts with synthetic touch, then repeat on hardware.
- Exercise repeated overhead-to-combat camera transitions while enemies are active. Check view choice, player identity and world/clock/HP/score continuity, reticle clearance, shot origin and physical-cover recovery. Check slow boundary approaches and jitter, not just hard switches.
- Test route connectivity and real swept movement separately. Touch-drive around cover, deliberately bump surfaces from multiple sides and reverse away under normal movement and dash. Report the sample count and any precise stuck coordinates; do not claim an exhaustive proof.

## Evidence and packaging
- Freeze one source snapshot for both exports; Android is signed ARM64 and Windows is a standalone x64 EXE with an embedded game pack. Record checksums and rerun tests against packaged content before handing off.
- Record real 16:9 Godot footage, then compress/verify playback. Label scripted desktop touch layout as such. Keep press art and Blender model renders separate from gameplay screenshots.
- Committing review media is not release approval. Keep binaries out of Git history and send private review packages separately until the maintainer approves a public release.
