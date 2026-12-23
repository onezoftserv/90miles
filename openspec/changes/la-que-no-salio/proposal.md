## Why

Islands 3 and 4 hold the most people and scenes of a run and get its shortest stays: a careful player alone leaves them in 108 and 106 s (medians, `docs/reviews/2026-12-22-fifth-run-review.md`, finding 5). On 160 islands read as the game builds them, what lies far from the raft is what already lies beside it: on a reef, 9.7 ropes, 8 pieces of wood and 2.7 tubes, most of them 40 to 95 tiles in. Moving the finds inland would only make the same errand longer. There has to be something there worth the walk, and the player has to know that it is there.

## What Changes

- **On islands 3 and 4, somebody left something far inland**: one of three, dealt by the run's number, never the same one twice in a run.
  - *La que no salió*: a raft finished in 1994 and never launched, up on blocks, with the sign VENGO AHORITA.
  - *La maleta de la suegra*: a wooden suitcase, three belts and a note: one thing and no more, she has counted them.
  - *La cápsula del tiempo*: a school's, 1986, to be opened in 2000. Nobody got around to it.
- **Each offers three things, named and counted, and gives one**: the sail, the nails and the lamp, or the tubes; the food, the suero, or the first-aid kit; the flares, the camping kit, or the children's letters (+15 Ánimo).
- **A red rag on a pole** flies over it. While it is out of view and nobody has been to it, the rag waves at the view's edge on that side, and the player says once which way it lies.
- **Nobody needs it.** The wood and the rope of a mend stay by the raft; whoever only wants to leave leaves.
- **Solo:** one player finds, chooses and carries it all. In a party the first to choose chooses for everybody, and what comes out lies on the ground for whoever wants it.

## Capabilities

### New Capabilities

### Modified Capabilities

- `island-generation`: ADDED "Something left far inland".
- `ui-shell`: ADDED "A red rag inland".
- `art-pass`: ADDED "What was left inland, drawn".

## Impact

- New: `scripts/levels/inland_pieces.gd`, `inland_pieces_tuning.gd` and `.tres`, `scenes/ui/inland_sign.gd`, `scenes/ui/edge_sign.gd` (what `SmokeSigns` and it share), three set pieces, three looks, `tools/art/tierra_adentro.py`.
- Changed: `IslandLayout` keeps one cell free on those chains' islands, `SetPieceSites.furnish`, `RunHud`, the run bot (`--inland=0|1`).
- **Seeds:** no terrain, place, pick-up or route of any island moves. One cell more counts as taken, so what is rolled later on free cells (a bush, a secret's hiding spot) can differ on the reef, the mangrove, the rocky key and the lighthouse.
