# Design: el-escondite

## Context

See proposal.md for why. The pieces this builds on:

- **El Chino** (`npcs/el_chino.tres`, `el-chino`).
  - One spawn rule, `Rule_coast`: scrub, chance 0.35, islands 2 to 2, no chain named. It is his companion-lot rule, because `CompanionLot.lot_rule` takes a companion's first ON_GENERATE rule.
  - His talk (`dialogue/el_chino_talk.tres`) opens "¡Shhh! Agáchate, socio, agáchate. La lancha pasó dos veces ya." His libreta line 2 says "Un tipo escondido en la manigua del cayo."
  - The npcs-dialogue scenario already meets "the man crouched in the scrub", but he is drawn standing: `NpcBody` draws `NpcLookData.frame_of(id)`, the look's `idle_down` frame 0.
- **The companion lot** (`CompanionLot`).
  - Seven companions are in it: Dayana 0.35 (reef 3–5), El Chino 0.35 (2), Yusnavy 0.25 (reef 4–5), Tania 0.25 (2), Marisol 0.2 (1), Alfredo 0.2 (reef 5) and Tomás 0.2 (reef 3–5).
  - Each rolls its chance from the run seed and picks one island of its range. The rolled ones stand, nearest first, at most `MAX_PER_RUN` (3). When none rolls, the nearest stands anyway.
  - Papo's wreck rule is not in the lot but counts toward the three. Yunior rolls on his own and does not count.
- **The keeper** (`NpcKeeper._place_all`, host). For each NPC it takes the first rule `NpcPlacement.rule_for` matches on this island (index range, chain or layout ids, route). It then skips the NPC when:
  - the rule is the lot rule and the lot did not plan this island;
  - the NPC stood `max_per_run` (default 1) islands already (`_may_stand`);
  - the NPC counts toward the three and three have stood.

  Alfredo's second rule (`Rule_lighthouse`: the lighthouse key, the keeper's house, no chance) stands him there whenever these checks pass. Where the lot puts him is unchanged.
- **Standing cells** (`NpcPlacement.cell_for`). The host takes the free cell, reachable from the landing, nearest the rule's POI anchor (never the anchor), of `DRY` ground: beach, dune, scrub, rock, hammock, cliff and steel deck. If the rule names `stand_terrains`, only those count. `el-manglar` kept the roots out ("people stand on sand or the hammock, never in the roots").
- **The mangrove key** (`chains/mangrove_maze.tres`, `el-manglar`, `la-desembocadura`).
  - POIs: the signature (the tour boat; the river mouth's launch on the `rio` look), then the guaranteed `hamaca_dura`, `cangrejal`, `ostionera` and `palm_grove`, with `poi_count` (5,5). The rental shack is a route starter, not one of the POIs.
  - `PoiPlacer._place_pois` places the signature, then the guaranteed POIs in list order. Each draws its anchor from the island's stream, then the rolled ones (the key has none).
  - The route starters (the skiff, the rental shack) come after the POIs and the pick-ups, on their own stream (`place_starters`), and each keeps its own minimum distance from every placed POI (`_anchor_fits`). The loot rows laid last (`las-plumas`) come after them.
  - The roots hide a player in any posture. The mid-band patrol can see the party only on the beach, the spit, the hammock or the water.
- **Conditions** (`ConditionCheck`). `CHAIN_FAMILY_IS` exists in `ConditionData.Kind`, with its field `chain_family`, but is not built: it warns and reads false. `DISTANCE_BAND_IS` asks the session's child with a `distance_band` method, so that `ConditionCheck` never names `IslandTravel`. `IslandTravel.chain_family()` already exists, for the weather (`el-alisio`).
- **The run bot** (`tests/helpers/run_bot.gd`) never talks to NPCs. `NpcBody` has no collision.

## Goals / Non-Goals

**Goals:**

- El Chino where the docs put him: hiding from the launch in the mangrove's roots.
- A hideout that tells the story even when he is not in it.
- Nothing moves that need not: the lot, its numbers and tests, the coast cay, the key's other POIs, its starters and its pick-ups.

**Non-Goals:**

- A patrol that searches the roots, or a hide-and-seek around the hideout.
- New items.
- A chance on the second rule. In v1 a matching rule always places (npcs-dialogue "A standing NPC on the journey").
- The camp ruin's texts and the tour boat's cooler (their own changes).

## Decisions

### D1. A second rule, as Alfredo's

`el_chino.tres` gains `Rule_hideout`, after `Rule_coast`: chain `mangrove_maze`, POI `escondite`, terrains the roots, no chance, no island range. The keeper's checks do the rest:

- He stands once a run (`max_per_run` 1), so a run that met him on the coast cay never finds him again.
- He counts toward the three companions (`CompanionLot.counts`).
- The lot's rule is still his first rule, so the lot, its plans and the lot bounds pinned in the companion tests are unchanged.

**Rejected:**

- **Moving his lot rule to the mangrove.** He would be met only in runs that take the mangrove, about half or fewer. The lot's chance and every lot bound would move, and his stealth skill would arrive an island later.
- **A rolled hideout** (chance 0.6, he stands where it rolls). See D3.

### D2. The doc's 60%

ISLANDS §3 writes "60%" beside "El Chino, hiding from a patrol". This change reads it as how often a party landing on the mangrove finds him there.

- On a mangrove at island 3 he stands unless the lot met him on the coast cay. Before island 3 at most two lot companions can have stood (Marisol on 1, Tania on 2), so the cap is never full there.
- At island 4 (about one run in ten that meets the mangrove, `el-reparto`) the companions of island 3 count too, and a full cap can keep him away.
- Measured over run seeds 1–400 (D8). No chance is tuned: the lot's 0.35 belongs to the companions' balance (`el-chino` through `tomas`).

### D3. The hideout: a guaranteed POI placed last

`pois/escondite.tres`:

- Category NPC_CAMP, placement INTERIOR, anchor terrain the roots, at least 12 tiles from the other POIs.
- INTERIOR means farther from water than the shore is wide. The painter counts the carved channels and ponds as water, so the hideout is off every channel's bank, deep in the ground the patrol never sees.
- It stands (a drawn lean-to, D5).
- Loot: a can of carne rusa (`canned_food`) and a plastic jug (`plastic_jug`), within 1 tile on the roots, its own group, never laid again. Both rows are laid last (`SpawnEntryData.laid_last`, from `las-plumas`): after the starters, with the pick-ups' dice, on cells nothing else holds, so they move no pick-up or starter, and a row with no room lays nothing and fails nothing.
- Features HIDING_SPOT and PATROL_SAFE, data tags that nothing reads yet.

The chain lists it last among the guaranteed POIs, with `poi_count` (6,6) and a walk band of 10–40 s. Its centre lies between the landing's reach and the far end (18–40 s), away from the beach the patrol watches.

**Placed last** (`PoiData.placed_last`, new; content-data "A POI placed last"):
- `_place_pois` passes over it without a draw and counts it toward the chain's six.
- `PoiPlacer.place_last_pois`, which the generator calls after `place_starters`, places it with the POI dice where the other POIs left them (nothing else draws from them after the POIs). It follows the usual POI rules and keeps at least its own 12 tiles from every POI and starter.
- Its stash is then laid last, with the pick-ups' dice (`place_last`).
- A required POI placed last that fits nowhere fails the attempt, and the island is drawn again; a rolled one is counted out.

So an island accepted on the same attempt keeps every POI, starter, route and pick-up it had without the hideout, which adds only its tarp, its stash and El Chino. Measured in D8.

**Rejected:**
- **Placing it with the other POIs, last in their list** (the first build). The five POIs kept their anchors. But each starter keeps its own minimum distance from every placed POI, so the skiff's and the rental shack's 12 tiles round the hideout changed their candidate lists, and a list of another length moves the draw. On the same attempt the starters moved on 66 of 94 standard seeds and 66 of 87 river-mouth seeds, and every bot run through the key played out differently.
- **Letting the starters ignore the hideout's distance.** Its tarp's cell would still leave their lists, so their draws would still move.

**The stash:** a man hiding from the launch eats what needs no fire (a knife opens the can) and keeps his jug. The key has no fresh water but the rain; with nylon the jug makes a still. Both items exist, so there are no new icons. Their worth is small on purpose: the hideout's prize is El Chino, and when he is not there the walk still pays something.

**Rejected:**

- **A rolled POI (chance 0.6).** `_place_pois` draws every rolled POI's roll before any placement. The key rolls none today, so the first roll would move every POI on every mangrove.
- **A hideout only when he stands.** The generator is pure on (chain, index, run seed), and whether he stands depends on the run's path (the cap, his coast cay meeting).

### D4. He stands in the roots

`NpcPlacement.cell_for` keeps `DRY` for a rule that names no terrain. When a rule names terrains, a cell must be one of them and either dry or in the new `HIDING` list (the roots).

- El Chino's rule names only the roots, so he stands on the free root cell nearest the hideout's anchor. The anchor holds the lean-to's decor and is taken. Ties go to the upper cell, so he is usually just north of his tarp, drawn behind it (D5).
- Every rule that names dry terrains (El Chino's scrub, Alfredo's, Yusnavy's rock, Yunior's dune and scrub) chooses exactly the cells it chose before.
- `free_cells` (where a role lays things) stays dry ground.

**Rejected:** dropping the roots from the walk filter for every rule. Ramón or a lot companion would then stand in the roots wherever a dry cell is a little farther.

### D5. Crouched while he waits; the lean-to

**The crouch.** `NpcLookData` gains `waits_in` (an animation name, empty for the standing frame). `NpcLookData.waiting_frame_of(id)` gives frame 0 of that animation, recoloured like every look frame, or the standing frame when there is none. `NpcBody` draws it.

- El Chino's look sets `crouch_down`, the frame a companion sits in aboard (`a-bordo`).
- The talk panel's figure (`NpcBody.portrait_of`) and the joined `CompanionBody` stay standing.
- It is data on his look rather than on a rule. He is crouched wherever he waits, and npcs-dialogue already meets "the man crouched in the scrub". A pose per rule would need the place RPC and the joiner's state to carry a drawing.

**The lean-to.** A hand-drawn 32×16 sheet: a blue tarp sagging between two root arches over a mat of palm leaves, dark outline. It is an upright decor look (offset 0, 8), so it sorts with the actors. It is one row tall (`rows_behind` 0), so nothing laid north of it hides behind the art, and El Chino just north of it shows above it.

The sheet is built by `tools/art/structures.py` from a temp recipe holding only it into `--out game/assets/art`. Its entry goes in the full recipe, and its licence block in both `License.txt` files (90 Millas own work, all rights reserved, like the other hand sheets).

### D6. His words

**`CHAIN_FAMILY_IS` is built.** It asks the session's child with a `chain_family` method, which is `IslandTravel.chain_family()`: the island's layout family, so a drawn island has the family it was drawn as. With no session or no island it is false. This is the same shape as `DISTANCE_BAND_IS`, so there is no load cycle.

**A greeting variant.**
- The talk gains a second `greet` state with that condition (mangrove) and priority 1.
- A companion's greeting is played by the companions' role (`CompanionKeeper.talk`), which read it with no talker, so only the plain entry could play. It now passes the talker, as `NpcTalk.talk` and the role's own chat already do. No other companion has a greeting variant (Ramón's play through his favours), so nothing else changes.
- Its first line is new: "¡Shhh! Agáchate, socio, métete en el mangle. La lancha subió por el caño dos veces ya, y entre estas raíces no me ve ni el satélite. ¿Tú tienes cara de chivato? No, tú tienes cara de balsero. Bien."
- The other two lines are the shared greeting lines 2 and 3. Elsewhere the plain greeting plays (`NpcTalk` picks the variant whose conditions hold, by priority).

**Place-neutral words.**
- Libreta line 2 becomes "Un tipo escondido de la lancha, agachao. Dice que candela de noche, ni pensarlo." The libreta picks its line by seed, with no conditions.
- His description says he is found crouched, hiding from the launch, in the coast cay's brush or among the mangrove's roots.

### D7. Solo and multiplayer

**Solo:** one player meets him in the roots, talks and he joins. Nothing needs a teammate.

**Multiplayer:** nothing new is sent.
- The host stands him as any NPC (`place` to every peer, joiners told).
- Every peer computes the crouched still from his look's data.
- The greeting's condition is read for the player who talks, like every talk variant.

### D8. Measured

**Where he stands** (the companion lot over run seeds 1–400, with the keeper's checks):
- The lot meets him on the coast cay on 141 seeds. A mangrove at island 3 finds him in the roots on the other 259 (65%), the table's "60%".
- At island 4 the companions of island 3 count toward the three, so he stands there on 233 to 255 of 400 (58–64%), the lower count when Papo's wreck stood at island 3.
- The journey offers the mangrove at island 3 on 341 of the 400 seeds and at island 4 on 43 (`el-reparto`).

**Generation** (island 3, run seeds 1–100, each look, against the key without the hideout):
- Standard: 91 seeds accepted on the same attempt, every POI, starter, route and pick-up the same on all 91. The other 9 needed another attempt (11 more in all); none fell back.
- River mouth: 91 the same way; 9 needed another attempt (13 more in all); none fell back.
- The first build, the hideout placed with the other POIs: on the same attempt the starters moved on 66 of 94 standard seeds and 66 of 87 river-mouth seeds (D3).

**Bands** (run bot, main 3cc30746 against this change, the same seeds):

| Lane | Main | This change |
| --- | --- | --- |
| Shipped journey, careful, seeds 1–20 | 10/20 | 10/20 (50%) |
| Shipped journey, four players, seeds 1–10 | 7/10 | 5/10 (50%) |
| Heading the mangrove, careful, seeds 1–20 | 11/20 | 13/20 |
| Heading the mangrove, four players, seeds 1–10 | 6/10 | 4/10 |

- Every run that does not land on the mangrove is the same run.
- Every run through the mangrove plays out differently, though the island is generated the same. The island's text gains the tarp and the stash, and the dice an island seeds from its text at load (the unknown plants, `Matas`; the buried caches) roll anew. So the mangrove part of each run is a new sample.
- Over the 30 runs heading the mangrove: 17 wins on main, 17 here. The losses: thirst 8, drowning 4 and a hammerhead on main; thirst 7, hunger 3, a hammerhead, a reef shark and one drowning here.
- Both shipped lanes are inside their bands, so nothing was tuned. Main's shipped four-player lane measured 7/10 (70%), over its band, before this change: a note for the rebalance.

## References

- **Brogue CE:**
  - `Movement.c` `freeCaptive` and `becomeAllyWith`. A captive waits at the place the level built for it (a horde whose leader is captive) and becomes an ally when the player frees it.
  - **Borrowed:** an ally found waiting at a place made for them, joining on one interaction.
  - **Rejected:** the shackles and the choice to free or leave: El Chino joins on a talk like every companion.
- **Shattered Pixel Dungeon:**
  - `levels/rooms/secret/RatKingRoom.java` `paint`: the Rat King sleeps in a secret room beside its gold. The room holds its loot whether or not anyone wakes him.
  - **Borrowed:** the stash lies at the hideout whether or not he is there.
  - **Rejected:** the hidden door. The hideout is drawn and can be found, only out of the way in slow roots.
  - `actors/mobs/npcs/Wandmaker.java` `Quest.spawnRoom`: a quest giver spawns at most once a run (`spawned`). **Borrowed:** he stands once a run.
- **DCSS:**
  - `dat/des/branches/swamp.des`, vault `nzn_swamp_weyward_sisters`, places a `good_neutral` spriggan among the swamp's trees. A peaceful figure comes with its place, and the place belongs to the branch's terrain.
  - **Borrowed:** the person and the place come together, the place fitted to the island's ground.
  - **Rejected:** a vault drawn by hand. The hideout is a POI the generator places on any seed.
- **Don't Starve Together** (wiki "Hermit Crab"):
  - A character lives at a home of her own on a particular island, where the player finds her each time.
  - **Borrowed:** a character's own spot on an island of their own kind.
  - **Rejected:** her task chain and slow warming. El Chino joins on the first talk, as every companion does.

## Risks / Trade-offs

- **[The cap]** At the hideout El Chino can take the third companion's place, so a lot companion planned for island 4 or 5 does not stand. → Alfredo's lighthouse rule does the same. The run still meets one to three companions, and the measure says how often.
- **[More attempts]** A hideout that fits nowhere once the starters stand draws the island again, so those seeds get a new island. → Measured (D8): 9 of 100 seeds a look, none falling back. The key's contents and the solo raft are pinned by the existing mangrove tests.
- **[Drawn behind the tarp]** North of a one-row lean-to he shows above it. If the art hid him, the prompt would still find him. → Checked on a capture.
- **[A companion in the roots]** A joined companion follows at its walk speed whatever the ground (`CompanionFollow`), as every companion already did on the key. → Unchanged. It keeps him from being left behind in the roots.

## Migration Plan

None. The data and the code ship together, and saves keep no island.

## Open Questions

None.
