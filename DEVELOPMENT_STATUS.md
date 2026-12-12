# Viewbreak 2.0 development candidate

## Integrated

- Endpoint flow and UI: title, separate survivor/sector selection, illustrated
  dispatch screens, large stateful mobile actions, scope/overhead presentation,
  readable touch instructions, defeat/victory and retry.
- Inputs: native Godot touch and desktop mouse, focus/cancel-safe dragging,
  optional left-side actions, aim sensitivity, reduced flashes and Android
  safe-area insets.
- Gameplay: one shared world with overhead and selectable first-/third-person combat, 12 clear relay positions across four
  three-relay deployable missions, four interceptors, map-local saved best
  scores, chains, ranks, attack warnings, and line-of-sight scope assist.
- Original presentation: ten survivor GLBs, four faction GLBs, three transit
  props, four authored sector layouts, original dispatch and loading artworks,
  native glyphs, title mark, and launcher layers. Sector story can be disabled.

## Gates

- Headless regression, synthetic touch and route/dispatch checks are reported
  in TEST_REPORT.md. Real rendered captures are from Godot on Linux, not Android.
- Packaging uses ARM64 Android and an embedded Windows x64 package. A device
  test remains important for launcher masks, touch reach, lifecycle and frame
  pacing; any unverified platform limitations must stay visible on handoff.
- Keep this candidate on the development branch pending owner review.
