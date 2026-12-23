## Why

For a player who knows the game the raft is always the right way off (whole-run review and fifth-run review, 2026-12-22). Mending a worn raft costs about 26 s and beach wood. Any other way leaves the finished raft on the beach, with its fittings and whatever its box holds, and the next island asks for six driftwood, two inner tubes, three ropes and two minutes of work again. So the safest boats of the game, which cost nails, resin and fuel to mend, are a mistake for whoever knows, and half the ways off are only taken by accident.

## What Changes

- A boat (the mended launch, the skiff, the rowboat, the family's boat, Ramón's, the fishing boat, the guard's dinghy) tows the party's finished raft when it leaves. It lies on the next island with the landing's usual wear, its fittings, its stove and its load.
- The boat's prompt says "Tu balsa va a remolque."; a way that cannot pull it says "Tu balsa se queda aquí."
- The raft is seen astern through the crossing.

## Capabilities

### Modified Capabilities

- `escape-routes`: a boat tows the raft, and each carrier's prompt says what becomes of it.
- `crossing`: what beaches on arrival counts a raft in tow, and the raft astern is drawn.

## Impact

`RouteData.tows_raft` on eight routes, `RaftTow`, `IslandTravel._tow_raft`, `CrossingTowLook`, `InteractPrompt`, two lines in `hud_text.tres`. Nothing new is sent and no save format changes: the raft lands through the same result as one that sailed.
