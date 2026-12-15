# Proposal: la-candela-del-farallon

## Why

`docs/ISLANDS.md` §5 gives the rocky key its escape routes: "Binoculars-and-swim (always), raft, signal boat (the cliff fire is visible for miles; also to patrols)". `la-piedra` built the key with its cliffs and rolls the fishing boat there, but a fire on the cliff tops is just a fire. The key's "Not yet" line and `TASKS.md` still list "the cliff fire seen by patrols". As built, the signal boat on the rocky key is the same 60% hail as on any reef. The key's one landmark for a signal, a cliff above the sea, means nothing.

`la-lancha-de-las-seis` gave the guard a radio: a report sets a run flag, and the next crossing meets the cutter. The cliff fire can use the same radio. That gives the doc's "also to patrols" a cost players already know, paid at sea.

## What Changes

- **A fire on the cliffs is a beacon.** Any lit fire standing on a cliff-top cell is a beacon (*la candela del farallón*). Only the rocky key has cliff tops, in both its looks (the bird colony and the quarry). The fire is the plain fire recipe, built, fed, rained out and put out as ever.
- **The fishing boat sees it from anywhere.** At the boat's hours (the first hour of the night, the last before dawn), while a beacon burns, a player hailing the boat needs no fire beside them, and the boat always stops. It does not use its 60% answer. Without a beacon, the boat works as before: a fire within 3 tiles and its hourly answer.
- **The guard sees it too.** A beacon that burns 20 s of the night (forty minutes of clock) is seen by the coast guard. That sets the run flag `candela_farallon_vista`, and every player reads its line once: "Esa candela en el farallón se ve desde Cayo Hueso…". The flag is one of the cutter's radio flags. So the next crossing the party launches, the fishing boat's included, meets the cutter, and the flag is spent. A beacon lit late, hailed at once and put out, or left behind, is never seen.
- **Hiding nothing else.** A patrol posted on the island sees a beacon's smoke as it sees any fire by the shore. The cliff tops are always within two tiles of the sea.
- **Data.** A new condition kind, `BEACON_LIT` (appended), holds while a beacon burns on the actor's island. `RouteData.sure_when` lists conditions under which a carrier that may not stop always stops. `CandelaTuning` (`candela_tuning.tres`) holds the beacon terrains, the night seconds, the phases that count and the flag. The fishing boat's fire rule becomes "a fire beside you, or a beacon". A refused hail still reads "Sin candela al lado no te ven.", now as the first reason of an either-or rule.
- **Words.** The rocky key's fishing-boat hint names the cliff fire and the guard. The flag has its line, in Spanish and English.
- **Run bot.** No rule: the bot never hails the fishing boat and never builds a fire on the cliffs. The bands confirm that nothing else moves.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `escape-routes`: ADDED "The cliff fire calls the fishing boat": a beacon meets the boat's fire rule for any hailer, and the boat always stops while one burns (`RouteData.sure_when`). It adds to "Signal a fishing boat" and "Carriers that may not stop".
- `guardacostas-stealth`: ADDED "The guard sees the cliff fire": a beacon burning 20 s of the night sets `candela_farallon_vista` once a stay, and the next crossing meets the cutter as after a passing boat's report.
- `content-data`: ADDED "The beacon condition" (`BEACON_LIT`, appended) and "The cliff fire's data" (`CandelaTuning`, its content check, the flag's line).

## Impact

- Code:
  - `ConditionData.Kind.BEACON_LIT` and `ConditionCheck`.
  - `RouteData.sure_when` and `IslandRoutes` (the hail).
  - `RouteRefusal`: an either-or rule reads its first part's reason.
  - New `CandelaTuning` (data) and `CandelaKeeper`: the host's watch on beacons, one per island with beacon ground.
  - `SandbarIsland.furnish`, which stands the keeper.
  - `ContentValidator`, for the tuning.
- Data:
  - New `candela_tuning.tres`.
  - `routes/fishing_boat.tres`: the fire rule and `sure_when`.
  - `cutter_tuning.tres`: `radio_flags` gains `candela_farallon_vista`.
  - `hud_text.tres`: the flag line.
  - `chains/rock_colony.tres`: the boat's hint.
- Tests:
  - New: `test_la_candela_del_farallon.gd` (the beacon, the condition, the sure stop, the guard's count, the tuning's check), `test_la_candela_del_farallon_solo.gd` (one offline player on a rocky key through the shell: the beacon calls the boat without a fire beside them; burning on, it sets the flag and the next crossing meets the cutter) and `test_la_candela_del_farallon_net.gd` (a client reads the flag line, and the hail by the beacon starts for the client too).
  - Updated: none. No existing test pins the boat's requirements or the condition kinds' count: the full suite passed unchanged.
- Docs: `docs/ISLANDS.md` §5 (the "Built as" and "Not yet"), `TASKS.md`.
- No new art or sound (the fire's own), no new autoload, nothing in `backend/`.
