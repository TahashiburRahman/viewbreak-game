# Viewbreak overnight state

- Run: `overnight-run`; cutoff 2026-12-13 09:00 Asia/Dhaka (03:00 UTC).
- Current verified candidate: v19 / 19.0.0 (Android 190000).
- Current phase: v19 export, runtime and expanded supplemental checks passed on both exact artifacts.
- Done: read branch guide, development status, QA report and brief; inspected PR #2, created isolated branch from development 9f18c6d. Baseline Godot 4.7.2 smoke passed 64 checks and normal headless launch passed. Remote game/runtime file hashes match tested baseline; old documentation and screenshots were not build inputs.
- Next: Verify both refs, then run v20 exact gates for the Surge Skimmer, local Sprint times, readiness cues and immediate retry ownership. Keep PR #2 and existing tags untouched.
- Known limits: No source blocker from v5 review; some isolated llvmpipe startup fixtures emit driver diagnostics; 238.63 ms worst sampled step with 256 forced concurrent bots. Native Android and Windows execution not yet verified.
- Current parallel lanes: graphics, accessibility, training, performance, independent QA and packaging (six GPT‑6.3 Astra subagents).
- Live work lock: see local evidence directory for expiry; resume only once no writer is active. No ongoing continuous-run guarantee; scheduled checkpoints can resume from verified state.

## Backlog

1. Per-sector Sprint practice statistics
2. Sprint ghost route display, local-only
3. Custom touch position editor
4. Touch opacity control
5. Controller rebinding and alternate stick curves
6. Distinct controller glyphs and menu help
7. Optional haptic cues with a global off switch
8. Menu and HUD text scaling
9. Optional high-contrast objective direction indicator
10. Previewable accessibility profiles
11. Longer Endless wave modifiers with isolated records
12. Optional directional movement coach
13. Fixed-seed practice sessions
14. Local run replay snapshots
15. New test-only challenge route
16. Separate ambient sound level
17. More arena-specific environmental cues
18. Save-media corruption and recovery audit
19. Headless low-memory startup check
20. Controller reconnect and Android lifecycle soak
21. Windows OS startup and controller test when available
22. Android same-signer update and local record retention on-device
23. Independent human stage readability/playability panel
