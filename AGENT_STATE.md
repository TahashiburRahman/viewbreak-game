# Viewbreak overnight state

- Run: `overnight-run`; cutoff 2026-12-13 09:00 Asia/Dhaka (03:00 UTC).
- Current verified candidate: v21 / 21.0.0 (Android 210000).
- Current phase: v21 exact export, runtime and supplemental checks passed on both artifacts.
- Done: read branch guide, development status, QA report and brief; inspected PR #2, created isolated branch from development 9f18c6d. Baseline Godot 4.7.2 smoke passed 64 checks and normal headless launch passed. Remote game/runtime file hashes match tested baseline; old documentation and screenshots were not build inputs.
- Next: Verify both refs, then build v22 No Guide practice, paused controls, Relay chime and view-reload soak. Keep existing tags and draft PR unchanged.
- Known limits: No source blocker from v5 review; some isolated llvmpipe startup fixtures emit driver diagnostics; 238.63 ms worst sampled step with 256 forced concurrent bots. Native Android and Windows execution not yet verified.
- Current parallel lanes: graphics, accessibility, training, performance, independent QA and packaging (six GPT‑6.3 Astra subagents).
- Live work lock: see local evidence directory for expiry; resume only once no writer is active. No ongoing continuous-run guarantee; scheduled checkpoints can resume from verified state.

## Backlog

1. Touch-button position editor with reset and safe-area snapping
2. Preset touch layouts for narrow phone, wide phone and tablet
3. Separate horizontal and vertical controller aim gain
4. Rebind desktop action keys with duplicate-key guidance
5. Alternate controller layout preset and button glyphs
6. Optional haptic cues with a global switch
7. Menu and HUD text scale preview with safe-area trimming
8. Accessibility profile preview and one-click defaults
9. Game-specific audio cue audition panel
10. Route selection and local comparison for untimed field practice
11. Fixed-seed Endless practice with isolated records
12. Descriptive restart and settings shortcuts in the pause controls card
13. Sector-specific weather on a reduced-effects budget
14. Training scenario for escaping cover without collision jitter
15. Shield practice drill with non-damaging timing cues
16. Sprint personal-best export as readable local JSON or text
17. Request-free load and return speed measurements on low-end Linux
18. Record corruption recovery workflow that never overwrites original data
19. Deterministic seed reporting and save migration stress
20. Quick pause/resume and camera continuity QA on slow renders
21. Physical Android arm64 install, launch and same-signer update when available
22. Actual Windows launch, viewport and controller QA when available
23. Save retention after a physical phone background/foreground cycle
24. Human playability, distinct readability and accessibility panel
25. Secure public binaries and release tags only with a supported authorized route
