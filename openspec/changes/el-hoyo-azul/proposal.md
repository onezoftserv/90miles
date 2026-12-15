# Proposal: el-hoyo-azul

## Why

`docs/ISLANDS.md` "Chain variants" gives the reef cay a second face, *the blue hole*: "a deep hole with the outboard, a lionfish ring, no cave (shade is the problem)", and its set-piece table already lists "Blue hole | Deep, cold, a sunk outboard motor at the bottom | Diving quest: 3 dives". The lionfish (`docs/BESTIARY.md` row 19) is still unbuilt, and `TASKS.md` marks both as this thread's (claimed in PR #277; coordinator, 2026-12-14 19:39 UTC: the lionfish as a STATIC_HAZARD sting, kept as plain data so the sea-creature work can extend it). `la-boya`'s `generation_overrides` let a variant change its painter and its guaranteed POIs, so the blue hole can be built as a variant of the reef chain. `lo-pesao` left the outboard motor (`wreck_motor`) with no use of its own ("the battery and the motor only matter through another change's favour"); the hole is where one is found, so it needs one.

## What Changes

- **The blue hole** (`hoyo`, weight 0.5 against the standard's 1.0: about one reef cay in three). The island is named "El hoyo azul". Its painter (layout rule `BLUE_HOLE`) and its guaranteed POIs are set by the variant's overrides; everything else is the reef chain's: its size and growth, its lobster traps (Ramón, Garrido and Eusebio stand there), its routes, pick-ups and creatures. On landing each player says "Mira eso: un hoyo azul en el medio del cayo. Ni una cueva pa' coger sombra... y allá abajo brilla algo." once.
- **The hole painter.** The reef's ground is painted as on the standard reef. Then a round hole is cut where the land is widest, at least 7 cells from the sea: deep water 3 cells round its middle, a ring of brackish water one cell wide round that (the rain that lies on top of a blue hole), and a rim of limestone rock round the ring. The hole joins no other water, so nothing swims in from the sea. The rank cut takes the hole's cells more, so the land count is what the standard reef's would be.
- **No cave.** The limestone cave (the reef's only sure shade, its two cups a day and its low-tide chamber) is not built: the variant's guaranteed POIs are the hole, the flotsam line, the palm grove and the empty raft. Shade comes from the palms, a roof a route brings, or a lean-to.
- **The hole** (`hoyo_azul`, a guaranteed POI in the cave's place): it stands on the rim (placed `LAGOON_EDGE`, land beside brackish water) with a sign: «CUIDAO: HOYO AZUL. EL FONDO NO SE VE.», and under it, in another hand, «Ahí abajo 'tá el motor de Chicho. El que lo saque, que lo use... si los peces león lo dejan».
- **Three dives for the outboard.** A dive counts when the diver spends 3 s of it (one breath; a dive lasts at most 5 s) within 1.5 tiles of the hole's middle. After three counted dives, any players' (the party's total), the outboard comes up onto the rim as a heavy find (`wreck_motor`, `lo-pesao`), and every player is told how many dives are done after each one. Solo, the one player makes all three dives.
- **The outboard on the raft.** A new raft fitting, the *Fuera de borda* (`raft_fuera_borda`: 1 outboard and 2 rope, 20 s at the raft), and a new vessel stat it sets, `VESSEL_MOTOR_SHARE` (0.35). A raft that leaves with it is pushed over the first 35% of its crossing by the motor, by the boatman's tow rule (crossing "The tow"); then the tank is dry and the motor comes off: the crossing's result and the next island's raft have no motor. Any outboard counts, so a motor rolled as a heavy find on any reef can be fitted too. A tow and a motor on the same crossing both cut it, the tow first.
- **The lionfish** (`pez_leon`, BESTIARY row 19), as data on the STATIC_HAZARD brain: 5 to 7 hang on the hole's brackish ring, at least 2 cells apart (a posts row appended last, so no other island's creatures move). It never moves. A player who touches it, wading or swimming, takes 15 damage and thirst ×1.5 for 60 s, and it bristles 4 s. 6 health: the spear kills it from 2 tiles in one blow; it drops a raw fish.
- **Hazards in the water column.** A static hazard whose data lives in deep water too (its domains name `DEEP`) touches swimmers in any water, not only waders in the shallows. The urchins, the stingray and the scorpion name no `DEEP` and behave as before.
- **Seen and drawn.** The album line, codex text and libreta note, and a lionfish sheet drawn by hand (red and white stripes, fanned fins).
- **The run bot** needs no rule for the hole: it walks round it, swims round a hazard it sees in the water (`los-gemelos`), and does not dive for the outboard (the bands measure the hole without its prize, the harder case). It no longer picks a palm or pick-up beside a seen hazard it steps away from (design D11), a stall the hole's island shapes showed.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "The hole painter", "The blue hole" and "Diving for the outboard".
- `creatures-ai`: ADDED "The lionfish"; MODIFIED "Hazards in the shallows" (a hazard that lives in deep water too touches swimmers in any water).
- `crossing`: ADDED "The outboard".
- `ui-shell`: ADDED "The lionfish and the hole in the album and the libreta".

## Impact

- Data: `chains/reef_traps.tres` (its variant `hoyo` with `generation_overrides` {layout_rule: BLUE_HOLE, guaranteed_poi_ids}), `pois/hoyo_azul.tres`, `creatures/pez_leon.tres`, a lionfish row at the end of `creature_posts.tres`, `recipes/raft_fuera_borda.tres`, the lionfish note in `apuntes.tres`, its art.
- Code: `BlueHolePainter` (new, layout rule `BLUE_HOLE`, the reef painter's ground with the hole cut), `ReefRingPainter.land_of` (an absolute extra for the rank cut), `IslandGenerator`'s painter table, `HoleDive` (new keeper: counted dives, the outboard raised), `StaticHazard.touching` (deep-water hazards touch swimmers), `ModifierData.Stat.VESSEL_MOTOR_SHARE` (appended), `MotorPush` (new: the cut and the spent fitting), `Crossing.launch`, `ContentValidator` (the new stat), `TerrainQuery.open_sea` and `CreatureNav.open_sea` (the water joined to the grid's edge, through mangrove roots too: the offshore spawns and the carriers' shore water keep to it, design D10), `ChainVariants.unpin` (tests).
- Tests: `test_el_hoyo_azul.gd` (the draw, the painter over 20 seeds and every reef stage, the hash of a standard reef, the open sea, the hole POI and sign, the posts, the lionfish's touch, the dives, the fitting and the cut), `test_el_hoyo_azul_solo.gd` (1 player, offline, through the shell on a real blue-hole seed), `test_el_hoyo_azul_net.gd` (host and client). The GUT pre-run hook holds the standard reef (design D12); the posts-order cases of `test_la_cantera`, `test_la_jauria` and `test_la_desembocadura` take the lionfish row last; the run bot's `_free_for` (design D11).
- Docs: `docs/ISLANDS.md` (the blue hole's "Built as"), `docs/BESTIARY.md` (row 19 as built), `TASKS.md`, `docs/CONTENT_MANIFEST.md`.
- No new autoload. Solo: every rule works with one player: the three dives are one player's, the outboard is rolled alone at its slow share (0.3), the lionfish are gone round or speared, and the fitting is made alone.
