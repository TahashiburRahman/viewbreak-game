# Viewbreak story · dispatch copy

Four short missions form one rescue effort. The civic system locked itself down after a blackout; the player is an emergency courier linking the city's evacuation grid. Mara (original new character) is a dispatcher, not a required player character. No assumed selection of Rafiq or another survivor.

| Sector ID | Narrative function | What the player actually does |
| --- | --- | --- |
| digital | Reopen roads and establish an outward signal | Reach three relays, defeat Signal Warden |
| orbit | Put a shuttle and research crew on the grid | Reach three relays, defeat Kepler Interceptor |
| quarantine | Restore a functioning emergency ward | Reach three relays, defeat Cordon Breaker |
| rift | End the interference that threatens those routes | Reach three relays, defeat Vault Colossus |

## Runtime integration

- Load the JSON by existing map ID (`MAPS[map_index].id`). Keep current map unlocks and ordering; briefing lines are intel, not assertions about this player's completion. No sequential gates.
- Show the selected briefing in the map picker and deploy/loading panel without a blocking tap. Toggle Dispatch story in Settings to hide it.
- Replace the existing relay notice with the corresponding line, indexed by `relay_stage - 1`. Keep mechanical alerts and the interceptor HUD intact; the line is not a new objective. Do not display it in the aim reticle. If loading or text decoding fails, use the current notices.
- Show victory copy below the score and before retry; never show it on defeat. No cutscene, new gimmicks, unlocks, narration requirements or hard wait timers. Minimize spoilers when inspecting the dossier.
