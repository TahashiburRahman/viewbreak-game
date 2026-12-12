# Viewbreak overnight state

- Run: `overnight-run`; cutoff 2026-12-13 09:00 Asia/Dhaka (03:00 UTC).
- Current verified candidate: v11 / 11.0.0 (Android 110000).
- Current phase: v11 source, live-physics WASD review, rendered Gold Sprint and both exact packages verified.
- Done: read branch guide, development status, QA report and brief; inspected PR #2, created isolated branch from development 9f18c6d. Baseline Godot 4.7.2 smoke passed 64 checks and normal headless launch passed. Remote game/runtime file hashes match tested baseline; old documentation and screenshots were not build inputs.
- Next: Verify both refs, then integrate v12 Sprint splits, keyboard scope, Memory pace and relay visibility. Keep PR #2 and existing tags untouched.
- Known limits: No source blocker from v5 review; some isolated llvmpipe startup fixtures emit driver diagnostics; 238.63 ms worst sampled step with 256 forced concurrent bots. Native Android and Windows execution not yet verified.
- Current parallel lanes: graphics, accessibility, training, performance, independent QA and packaging (six GPT‑6.3 Astra subagents).
- Live work lock: see local evidence directory for expiry; resume only once no writer is active. No ongoing continuous-run guarantee; scheduled checkpoints can resume from verified state.

## Backlog

1. Per-relay Sprint split feedback
2. Optional keyboard scope toggle
3. Signal Memory playback pace
4. Per-sector Sprint practice statistics
5. Sprint ghost route display, local-only
6. Custom touch position editor
7. Touch opacity control
8. Controller rebinding and alternate stick curves
9. Distinct controller glyphs and menu help
10. Optional haptic cues with a global off switch
11. Menu and HUD text scaling
12. Optional high-contrast objective direction indicator
13. Previewable accessibility profiles
14. Longer Endless wave modifiers with isolated records
15. Optional directional movement coach
16. Fixed-seed practice sessions
17. Local run replay snapshots
18. New test-only challenge route
19. Separate ambient sound level
20. More arena-specific environmental cues
21. Save-media corruption and recovery audit
22. Headless low-memory startup check
23. Controller reconnect and Android lifecycle soak
24. Windows OS startup and controller test when available
25. Android same-signer update and local record retention on-device
26. Independent human stage readability/playability panel
