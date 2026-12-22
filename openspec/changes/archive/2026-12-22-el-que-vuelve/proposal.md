# Proposal: el-que-vuelve

## Why
In co-op a player who died watched until the run ended. The co-op review of 2026-12-22 measured it: somebody died in 14 of 24 bot runs, and the first to die then watched for 11 minutes on average, 29 at most. The owner chose on 2026-12-22 that a dead friend comes back once a run, with the others, on the next island, weak and with an empty bag.

## What Changes
- A dead player lands alive with the party on its next island, once a run: 30 health, the other meters at half, nothing in the bag but keepsakes and the pieces of the secret.
- The dead player reads whether they come back; the living read that reaching the next island brings their friend back, and who is back when they land.
- The living put down the death they carried for whoever is back.
- Leaving the game and joining again no longer brings a dead player back at once as somebody new.
- A co-op run left for later keeps who has already come back.

## Impact
- Specs: coop-networking, ui-shell, survival-meters.
- Code: `ComeBack`, `SurvivalMeters`, `IslandTravel`, `CoopSession`, `AnimoPlaces`, `Luto`, `Libreta`, `PartySaveKeeper`, `RunSnapshot`, the run HUD.
- Solo does not change: with one player a death ends the run.
