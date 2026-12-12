# Viewbreak overnight state

- Run: `overnight-run`; cutoff 2026-12-13 09:00 Asia/Dhaka (03:00 UTC).
- Current verified candidate: v6 / 6.0.0 (Android 60000).
- Current phase: v6 source, independent review, Linux gameplay clip and both exact platform exports verified.
- Done: read branch guide, development status, QA report and brief; inspected PR #2, created isolated branch from development 9f18c6d. Baseline Godot 4.7.2 smoke passed 64 checks and normal headless launch passed. Remote game/runtime file hashes match tested baseline; old documentation and screenshots were not build inputs.
- Next: verify branch and package availability, then build v7 around post-run challenges, clearer controller/touch feedback and saved preferences. Preserve PR #2 and existing history.
- Known limits: No source blocker from v5 review; some isolated llvmpipe startup fixtures emit driver diagnostics; 238.63 ms worst sampled step with 256 forced concurrent bots. Native Android and Windows execution not yet verified.
- Current parallel lanes: graphics, accessibility, training, performance, independent QA and packaging (six GPT‑6.3 Astra subagents).
- Live work lock: see local evidence directory for expiry; resume only once no writer is active. No ongoing continuous-run guarantee; scheduled checkpoints can resume from verified state.

## Backlog

1. Daily dispatch rotation
2. Lowest-score practice route
3. Map best and next threshold
4. Ability cooldown meters
5. Action-chain expiry feedback
6. Replayable mission modifiers
7. Endless extraction variant
8. Post-run stats
9. Accessible reticle presets
10. Left-handed layout improvements
11. Dim HUD option
12. Controller menus and bindings
13. Adjustable input sensitivity curves
14. Persist touch HUD arrangement
15. Boss warning readability
16. Challenge medals
17. Offline records per mode
18. Opt-in performance overlay
19. Grid path search budget
20. Runtime pool for short-lived effects
21. Wave transition announcements
22. Distinct sector lighting
23. Fixed-seed run comparison
24. Native Android lifecycle interruption test
25. Config corruption recovery
26. Visual settings comparison
27. Pause/resume with pointer cancellation
28. Warm-start and long-soak metrics
