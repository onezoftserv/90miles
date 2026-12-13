# Proposal: los-restos

## Why

The harsh review of 2026-12-12 (main 8edb713, play-evidence F2, reef-and-finale F2) found the typical loss is a 10 to 20 minute raftless march: 26 of 31 solo losses ended on an island reached with the raft at 0, lasting 291 to 1,222 s there. A raft that comes ashore with less integrity than the landing's lashing wear (30, plus 5 a ramp stage) and did not set out whole simply vanishes as the fade lifts: the site is empty, the cajón's load is gone, and the lone player rebuilds from nothing on a reef with two coconuts. Don't Starve Together's lost boat leaves part of what it was made of; here the wreck leaves nothing.

## What Changes

- **What the raft leaves.** A raft that came ashore whole (the sturdiest intact raft, "Beaching by vessel") but was worn to 0 by the landing leaves its salvage on the next island's raft site, as inputs already in: its 2 inner tubes, 3 of its 6 driftwood and 1 of its 3 ropes (`CrossingTuning.salvage`, never past what the site asks). The rebuild still asks 3 driftwood, 2 rope and all its work.
- **The cajón's load comes ashore.** What its cajón carried lies on the land round the site, one pick-up per stack, with the uses and freshness it had; a sealed bundle comes out opened, its stacks loose and its cloth beside them.
- **Said once.** Every peer's notice row says "La balsa se desarmó al llegar. Lo que quedó 'tá ahí pa' armarla otra vez." for 6 s, outlasting the travel fade.
- **Unchanged.** A raft the sea broke is lost with its cajón, as before; a raft that beaches keeps everything, as before; a capture's restart or release beaches and salvages nothing; the fittings and the stove of a raft worn to 0 are lost with it.

## Solo

Works with exactly 1 player, offline: the lone player lands to a site already holding the tubes and half the wood and rope, and the cajón's load beside it. 1-player tests in `test_los_restos.gd`; host and client in `test_los_restos_net.gd`.

## Capabilities

- Modified: `crossing` ("Lashing wear on arrival", "The cajón crosses with the raft", "Launch warning and refusal").
- Added: `crossing` ("Salvage from a raft lost to the landing").

## Impact

- Data: `crossing_tuning.tres` (`salvage`), `hud_text.tres` (`raft_salvaged`).
- Code: `IslandTravel` (`salvage_kit`, set by `travel`, laid by `_load`), `SandbarIsland.salvage_raft` and `salvage_cells`, `BuildSite.put_in`, `WorldItem.spoil_left_s`, `CoopSession.raft_salvaged` (`tell_raft_salvaged`, `receive_raft_salvaged`), `RunHud` (the notice).
- Balance: raftless landings no longer start from nothing; the late-game difficulty is re-measured by the thirst thread's re-tune.
