# Proposal

## Why

`docs/CHARACTERS.md` says El Chino is "Found on a mangrove island hiding from a patrol". `docs/ISLANDS.md` §3 lists "El Chino's hideout | El Chino, hiding from a patrol | 60%" among the mangrove's POIs. When `el-chino` was built there was no mangrove, so he was stood in the coast cay's scrub instead (`TASKS.md`: "no mangrove chain is built"). The mangrove key now exists (`el-manglar`, `la-desembocadura`), and `TASKS.md` still lists "El Chino's hideout" among its follow-ups.

The key's roots are the one ground where the patrol never sees anyone. A man crouched in them, hiding from the launch, is the island's story told without a word.

## What Changes

- **A sixth POI on the mangrove: the hideout (`escondite`).** It is a low blue tarp tied between the roots. It stands inland in the roots, away from the beach, the channels and the hammock, the ground the patrol can see. It lies 10 to 40 seconds' walk from the landing at root speed, on both looks of the key. It is guaranteed and placed last, after every other POI of the key and its starters (the skiff, the rental shack), so everything the key had keeps its cell (design D3). It holds his stash, laid once and last: a can of carne rusa and a plastic jug.
- **El Chino hides there.**
  - His lot rule on the coast cay stays as it is (island 2, chance 0.35).
  - A second rule stands him in the roots beside the hideout on any mangrove key, when he has not stood anywhere else that run and fewer than three companions have stood. This follows Alfredo's rule at the keeper's house.
  - On a mangrove at island 3 he is there in about two runs out of three, which is how this change reads the design's "60%" (design D2).
  - A run that met him on the coast cay finds the hideout empty.
- **A POI placed last.** A POI may be marked to be placed after the island's other POIs and starters, on the POI dice where they stopped. The first build placed the hideout with the other POIs and moved the skiff on most seeds, because a starter keeps its distance from every POI (design D3).
- **Standing in the roots.** A spawn rule may name the mangrove roots among the terrains its NPC stands on. A rule that names no terrain still stands its NPC on dry ground only, so every other NPC stands where it stood.
- **Crouched.** El Chino is drawn crouched while he waits to be met, on the coast cay and in the roots. This is data: the still frame his look stands in. His portrait in the talk panel stands, and so does the companion who walks with the party.
- **His words.**
  - On the mangrove his greeting opens with the roots. This is a variant of his greeting on a condition the game now checks: `CHAIN_FAMILY_IS`.
  - His libreta line and his description no longer say he can only have hidden in the coast cay's brush.
- **Run bot.** The bot never talks to NPCs. The bands are measured because the hideout adds a walk, a stash and a companion, and can cost an attempt (design D8).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: ADDED "El Chino hides in the mangrove's roots" (the second rule), "A rule that stands its NPC in the roots", "El Chino's greeting in the roots" and "El Chino waits crouched".
- `island-generation`: ADDED "The mangrove's hideout" (the guaranteed POI, where it stands, its look and its stash); MODIFIED "Starter POIs" (they come before the POIs placed last), "Mangrove ground" and "Mangrove maze contents".
- `content-data`: ADDED "The chain family condition" (`CHAIN_FAMILY_IS` holds on an island of the named family) and "A POI placed last".

## Impact

- **Data:**
  - new `pois/escondite.tres`;
  - `chains/mangrove_maze.tres`: the guaranteed list, the POI count of six and the walk band;
  - `npcs/el_chino.tres`: the second rule and the description;
  - `dialogue/el_chino_talk.tres`: the greeting variant;
  - `dialogue/el_chino_libreta.tres`: one line reworded;
  - `scenes/npc/looks/el_chino.tres`: the still he waits in;
  - `assets/art/structures/decor_art.tres`: the hideout's look.
- **Art:** one hand-drawn sheet, `tools/art/fixes/structures/escondite.png` built to `game/assets/art/structures/escondite.png`, with its recipe entry and licence lines.
- **Code:**
  - `PoiData.placed_last`, `PoiPlacer.place_last_pois` and its call in `IslandGenerator.attempt_island`, after the starters;
  - `NpcPlacement.cell_for`: the roots, when a rule names them;
  - `NpcLookData`: the still a standing NPC waits in;
  - `NpcBody`: draws that still;
  - `ConditionCheck`: `CHAIN_FAMILY_IS`;
  - `CompanionKeeper.talk`: a companion's greeting is read for the player who talks, so its variants can play.
- **Tests:**
  - new `test_el_escondite.gd`, `test_el_escondite_solo.gd` (1 player, offline, through the shell) and `test_el_escondite_net.gd` (a host and a client);
  - re-pins, dated: `test_el_manglar.gd` (the standing POIs), `test_las_plumas.gd` (rows laid last on the mangrove, the stash among them) and `test_mono_y_pomo_solo.gd` (El Chino's standing figure is his crouch).
- **Docs:** `docs/ISLANDS.md` §3, `docs/CHARACTERS.md` (El Chino) and `TASKS.md`.
- **Multiplayer:** nothing new is sent. The host stands him as it stands any NPC, and each peer draws the crouched still from data.
