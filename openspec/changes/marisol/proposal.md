# Proposal: marisol

## Why

Papo, Dayana, El Chino, Yusnavy and Tania are built. `docs/CHARACTERS.md` lists Marisol next: 24, seven months pregnant, from Cienfuegos; her husband was on the raft and did not surface. She is found on a sandbar under a palm, rationing one coconut a day. She has no skill while pregnant, but people soften toward a party with her: Rodríguez releases the party on the first capture with her, once. Her need is the hardest in the lot: thirst x1.5, she cannot swim at all, she rides only a raft, a boat or the almendrón, and leaving her behind costs everyone 15 morale. In *Todos* the credits say the baby's name.

## What Changes

- **Marisol is content** (`resources/npcs/marisol.tres`, `dialogue/marisol_talk.tres`, `dialogue/marisol_libreta.tres`, `scenes/npc/looks/marisol.tres`). Her rule stands her under a palm of the sandbar (new `NpcSpawnRuleData.stand_by_palm`), island 1, chance 0.25, through the lot. Her block holds company, thirst x1.5, no swimming, no climbing, the vessels RAFT, BOAT and CAR, and `left_behind_morale` -15 (new `CompanionData` field).
- **The lot of five**: Dayana and El Chino from 0.5 to 0.45, Yusnavy and Tania from 0.35 to 0.3; seeds 1 to 400 meet 1/2/3 in 172/127/101.
- **The captain softens** (data only): `beat_la_captura` gains a first `open` entry (priority 10) for a party with Marisol (`companion_marisol_alive`) that has not used it (`captura_marisol`): Rodríguez sees the belly, she speaks, he lets the party go at the next island and writes that the boat was empty. No plea, no check, nothing taken.
- **Companions go with a capture's outcome**: a release or a restart moves the whole party (`IslandTravel.party_moving`), and every living companion on the island goes with it, so her release does not leave her behind.
- **The sea**: a companion who cannot swim, or must be carried, aboard a vessel that breaks is held up by a broken raft's spare inner tube or a rider's own float, one each (`CrossingResult.tubes_left`, `floats_worn`, read through `IslandTravel.landed_results`); with none left it drowns.
- **Refusals**: a companion standing by a launch whose vessel it refuses calls out its `refuse_vessel` line (`CompanionKeeper.refuses`); the launch prompt already names who stays.
- **Left behind**: every living player's morale drops by the block's `left_behind_morale`.
- **The ending**: `ending_todos.tres` gains a `baby` slot after the credits: the baby is Esteban, like his father. Lost, a coconut with one sip marked on it lies on the empty chair in *Los que llegamos*.

## Solo

One offline player meets her under a palm on the sandbar, keeps her, watches her drink half again as fast, sees the launch prompt name her for the dolphins, is caught by a squad and released at the next island with her (the second capture plays as usual), rafts on with her and lands: *Todos*, ending with the baby's name. A raft that breaks with a spare tube keeps her; with none it drowns her. Left behind, she costs the player 15 morale and leaves her coconut on the chair. `test_marisol_solo.gd` plays it through the real shell; `test_marisol.gd` holds the pure rules and the lot of five; `test_marisol_net.gd` checks a client's talk, the softened capture and the release with her on both peers, her refusal call and the morale drop on the client, and a joiner.

## Out of scope

- The almendrón and the board as routes (neither is built; her list already names the car and leaves out the board).
- Every other NPC softening toward her (only Rodríguez's capture scene exists).
- The whole-party capture on the final crossing, which ends the run as *Devuelto* with no scene.
- Climbing (nothing in the game climbs yet).
- AI lines (handwritten in v1).
