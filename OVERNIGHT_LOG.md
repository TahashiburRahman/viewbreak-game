# Viewbreak overnight endurance log

- 2026-12-12 18:32 UTC / 2026-12-13 00:32 Dhaka · Experiment opened. Owner confirmed 09:00 Dhaka cutoff (03:00 UTC) and later authorized tested, packaged versions on main. Work starts in overnight-run only.
- 2026-12-12 18:33 UTC · Pre-check: PR #2 is an earlier v0.1.7 art pass against main. Leave its branch and settings untouched. Start independently from the newer reviewed Godot 2.1.0 development commit 9f18c6d; no forced Git updates. Actual sector display names are Floodline, Falling Signal, Cinder Clinic and Signal Fault; use these instead of stale brief labels.
- 2026-12-12 18:34 UTC · Baseline: Linux Godot 4.7.2 smoke 64 passed, exit 0. Normal headless boot to menu for 90 frames, exit 0. No errors or warnings in those runs. No native mobile/Windows runtime claims. Six GPT‑6.3 Astra lanes launched in parallel, plus root integration.
- 2026-12-12 18:35 UTC · Cycle 1 audit independently reproduced two outcome defects (dead player could win on a same-tick interceptor hit; defeat duration increased after game over). Keep release labels separate from local and headless checks.
