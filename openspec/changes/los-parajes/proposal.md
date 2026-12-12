# Proposal: los-parajes

## Why

The owner played latest main by hand on 2026-12-12 and said: "the island is bigger but the new part is almost empty", then "after restarting the island looked exactly the same, arent we using a randon generator?".

Both are true. `islas-grandes` (PR #154) grew the sandbar and the coast cay with new land and brush only, by design ("no pick-up, palm, sign ... is added"), and `brazos-lejanos` (#155) filled the far arms of the generated reefs only. Measured on main: 41% of the sandbar's walkable land and 48% of the coast cay's lies more than 10 steps of walking from anything at all (a pick-up, a palm, a sign, a spawn, a workbench). And islands 1 and 2 are handmade layouts that never read the run seed (`IslandSource.resolve` returns them unchanged), so every run starts on the same sandbar: the generator only ever drew islands 3 to 6, which the owner had not reached.

## What Changes

- **Parajes.** A new content type, `game/resources/parajes/` (`ParajeData`): a place laid on the empty ground of a handmade island, with its own patch of ground (a biome), a landmark, a sign, what it holds, who lives there and sometimes a changed coast (a point grown into the sea, a cove bitten into the shore). Six to start, in Cuban Spanish first:
  - **Se vende balsa** (raft for sale, from `docs/ISLANDS.md`, never built until now): a half-built raft and a hand-painted SE VENDE sign; 2 inner tubes, 3 driftwood, rope 50%.
  - **El bote varao** (the stranded boat): a holed fishing boat in a cove the sea bit into the shore, its name on the bow; nails, a rag 60%, fishing line 40%.
  - **El campamento de los que se fueron** (the camp of the ones who left): a tarp lean-to whose shade is a roof to rest under, cold embers, a drag mark down to the water and their note; a rag, dry grass, a rain cup 40%.
  - **El diente de perro** (the dogtooth rock): sharp shore rock grown out as a point, with 2-3 tide pools; oysters, conch 60%, salt 50%.
  - **El monte** (the thicket): a big patch of scrub to hide in; sea grapes, dry grass, wild tobacco 30%, a hutía 70%.
  - **La colonia** (the rookery, coast cay only): a sand point with a gull colony and its eggs; the colony screams if a player walks by upright.
- **Dressing from the run seed.** A handmade layout with `parajes` rules (`ParajeRulesData`: the sandbar and the coast cay) is dressed for each run by `ParajeDresser`: 3 or 4 zones on the emptiest ground (at least 10 steps from anything, 12 tiles apart), a paraje drawn by weight for each, laid only if every piece and every place drawn stays reachable on foot. The island's own places, and the ground within 5 tiles of each, are never changed. Every choice is an integer draw from SHA-256 seeded streams, so every peer dresses the same island.
- **Seed 0 is the island as drawn**, for tests and the dev scenes; the shell never rolls 0.
- **Run start.** The shell dresses island 1 from the seed before building it. Island 2 is dressed on a worker thread while the party is on island 1 (`IslandSource.prepare`), as the reefs are.
- **Co-op.** A dressed island carries an island hash (the SHA-256 of `ParajeText`, its canonical text), sent in travel messages and the world state like a reef's. A client builds the first island as drawn until the world state names the seed, then builds the host's; a client whose dressing differs asks the host for the text once.
- **Creatures from the layout.** A layout may stand creatures at cells (`creature_glyphs`); the host spawns them with the island's posts.
- **Art.** The camp's tarp lean-to (`rancho.png`, drawn by hand in the master palette and rimmed by `tools/art/structures.py`); the boat and the half-built raft reuse the holed boat-deck frame and the half raft-site frame.

## Measured

| | empty ground as drawn | dressed, mean of 20 seeds |
| --- | --- | --- |
| Sandbar (island 1) | 41.3% | 15.3% |
| Coast cay (island 2) | 48.2% | 17.5% |

Empty ground: land reached on foot farther than 10 steps from anything standing. 60 seeds dress 60 different sandbars and 60 different coast cays; dressing takes about 0.3 s.

## Solo

Every paraje works with exactly 1 player, offline: nothing in it needs a teammate (the hutía is caught alone, the colony is passed crouching, the camp's roof is rested under alone). Placement is checked from the solo spawn: every piece laid and every place drawn stays reachable on foot. `test_los_parajes.gd` starts solo runs through the shell (the first island is the run's own; "Otra vez" starts on another sandbar; seed 0 keeps it as drawn).

## Impact

- Data: `game/resources/parajes/*.tres` (new folder), `islands/sandbar.tres` and `coast_cay.tres` (`parajes` rules), `assets/art/structures/decor_art.tres` (three looks), `rancho.png`.
- Code: `ParajeData`, `ParajeRulesData`, `ParajeDresser`, `ParajeText`; `IslandSource` (resolve, prepare, text), `IslandTravel` (follow and load by hash), `CoopSession` (`is_travel`, `request_island`), `GameShell` (seed first, never 0), `IslandLayout` (`creature_posts`, `shelter_cells`), `CreaturePosts`, `RaidDirector._taken`, `SandbarIsland._place_shelter`.
- No new autoload. The reefs (islands 3-6) are unchanged, and so is the ghost net.
