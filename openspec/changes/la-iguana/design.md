# Design: la-iguana

## Context

`docs/BESTIARY.md` row 27: the iguana, on the rock and the storm key; "passive by day; bites if cornered; food 30"; 10 health, 8 damage; counter "approach from behind at noon when it is sluggish"; "the Bahamas kind. It has seen more rafts than you have." The only shy prey so far is the hutía (`el-rastro`, `la-jutia`): `PassiveFlee` notices a standing player within a radius, flees straight away, cowers when tired or cornered and is caught by a held interaction (instantly with the net or the snare in hand). Its design rejected a cornered creature that fights. The iguana needs exactly that, and two things no creature has yet: a side it cannot see, and an hour of the day when it is slow.

The island clock already marks noon (`DayClock.is_midday`: 10:00–16:00, read by sunburn, the soak and the fire's heat). Creature positions, facing, state and windup already reach every peer. Players interact within 1 tile (`InteractionPicker.REACH_PX` 16 px) and a fist reaches 1 tile.

## Goals / Non-Goals

**Goals:** the iguana as data on the existing brain; the counter works as the bestiary says, and only that way without a tool; a cornered iguana is a real but small danger; the hutía is unchanged; solo first; the rocky key gains game and the storm key gains its first creature.

**Non-goals:** iguanas in trees or water; a night hideout; the run bot hunting it (it does not hunt hutías); new sounds (the existing ones are reused until the sound pass).

## Decisions

### D1. One brain, data-driven: four new fields and the attack fields

The iguana is `PassiveFlee` plus `CreatureData` fields that default to the hutía's behaviour: `look_round_s` (Vector2, zero = never turns), `rear_sight_factor` (1 = sees all round), `midday_factor` (1 = noon changes nothing) and `notices_crouching` (false = a croucher is never noticed). The bite reads the existing `damage`, `attack_range_tiles`, `windup_s` and `attack_cooldown_s`: a creature of this brain with no damage cowers when cornered, exactly as before. A second brain was rejected, because flight, leash, cower and catch would be copied. Per CLAUDE.md, a crab must never need a script, so a future shy lizard or bird is a file.

New states are appended (IDLE, FLEE, COWER, then BASK, BAY), so the hutía's synced ids and sounds keep their numbers.

### D2. Facing left or right while it rests

At rest the iguana faces left or right, never up or down: its frames are side-on and mirrored by the sign of its facing (`CreatureAnim.flipped`), so what a player sees is exactly what it sees. The look-round turns it to the other side after a time drawn on the host's world dice between `look_round_s.x` and `.y` (4–8 s), stretched by 1/`midday_factor` at noon (8–16 s). Entering rest, or on its first tick after it is posted, it snaps to the side of its last x. Behind means on the far side of its facing (the dot product is below zero); square to its side counts as in front.

### D3. The blind side only while it rests

The rear share applies only in IDLE and BASK. Once it flees or is at bay, it notices all round at its full (noon-scaled) sight, or it would lose a pursuer the moment it turned its tail to them and stop after a tile.

### D4. Numbers: why a quarter and a half

The catch and the fist both reach 1 tile (16 px). Sight is 5 tiles. Behind it, a quarter of that is 1.25 tiles (20 px) outside noon, more than the reach, so a walker from behind is noticed before they can touch it. At noon it is half: 0.625 tiles (10 px) behind, which leaves a 6 px band (10 to 16 px) to stand in. A crouched approach (2 tiles/s) crosses that band in 0.19 s, so a player who comes up slowly can stop in it. In front at noon the sight is 2.5 tiles. Running multiplies every radius by 1.5 (the hutía's rule): 0.94 tiles behind at noon, so a runner can still technically stop in the band (15 to 16 px), but they would have to stop within one pixel. Speed is 5 tiles/s (the hutía's; between a walk of 4 and a run of 6), 2.5 at noon (slower than a walk). The leash is 9 tiles and the cower 3 s (the hutía's). Health 10 and damage 8 are the bestiary's. The bite reaches 1 tile, winds up 0.5 s and rests 1.5 s after, so one bite every 2 s.

### D5. Crouching does not hide a player from it

The hutía's counter is the crouch. If the iguana kept it, a crouched approach from any side at any hour would work, and the bestiary's counter would be pointless. `notices_crouching` is true for the iguana: the crouch only slows the approach (D4).

### D6. Cornered: at bay, it bites

This is borrowed from all three roguelikes (below). It turns at bay only when it has had no step for `CORNERED_S` (0.3 s), the pause DCSS gives before a cornered monster fights. A creature tired at its leash cowers and never bites, so a player who runs it down at noon catches it unhurt, and the bite punishes trapping it against the sea. At bay it faces the nearest player it notices (that player is its `chase_target`, so companions see it as after someone and a blow is not a sneak blow while it fights). The windup fills `Creature.windup` (the drawn tell and its sound) while that player is within reach and on their feet (not downed, not held by a squad). Out of reach, the windup drops. Each tick it is not winding up, it tries a step away from them; if one opens, it flees again (DCSS: "if we were able to move since becoming cornered, resume fleeing"). It noticing nobody returns it to rest. The bite is `CreatureWorld.pinch`: health only, the cause is its id.

### D7. Noon: BASK

At noon (`CreatureWorld.is_midday()`, which reads the sky's clock, as sunburn does) its sight, its speed and its glances are scaled by `midday_factor`, and the IDLE state is called BASK. Every peer can see the hour in its pose (D10), and the libreta's mark can name it (D11). Noon slowing a cold-blooded creature runs against nature (heat makes a real iguana quicker), but the bestiary's counter is noon, and the game reads it as "full of sun and lazy". The bestiary's "passive by day" is its disposition. Nothing new happens at night: it never attacks unprovoked, and noon stays its weak hour.

### D8. A blow makes it look

A blow it survives (`on_struck`) makes it notice the striker for its `retreat_time_s`, whatever the side, the hour or the crouch. Otherwise a fist from behind at noon (3 × the sneak 3 = 9 of its 10 health) would leave it basking with 1 health. The hutía has 4 health and always dies to the first fist, so this changes nothing for it.

### D9. Posts, last in the table

There is one creature post row: `iguana`, chance 1, chains `rock_colony` and `storm_family`, terrain ROCK, DUNE and SCRUB, 2–3 posts, at least 6 tiles walked from the landing, clear by 3 tiles. It is appended after the quarry's scorpions, because rules roll in table order and every rule draws its dice on every island, so no other post moves (la-piedra "Posts round a POI"). `docs/ISLANDS.md` says the storm key has no creatures (el-ciclon), but the posts every cay gets (a crab nest, gulls, a stray dog) stand there too; the line is corrected. The iguana is its first creature of its own: the bestiary puts it there, and it never chases anyone through the hurricane. The quarry keeps its scorpions, and its iguanas stand on the rest of the rock.

### D10. Art

The sheet is hand-drawn and side-on, 7 cells of 16×16: idle ×2 (head bob), move ×2, bask, bay and cower. The cower is its own frame (pressed flat, eyes open) so a tired iguana does not read as a basking one. The colours are the master palette's greens with the Bahamas rock iguana's grey-green and a pale dewlap. It is built through `tools/art/creatures.py` with a temporary recipe of only the new hand sheet, then appended to the full recipe. The raw iguana icon is drawn the same way (`items.py`).

### D11. Album and libreta

The sight line is under 70 characters with no swear words (the album tests). The note does not count while it is FLEE, COWER or BAY. Its perk is AWARE_MARK on BASK: "Marca la iguana cuando se tira a coger sol." It is the one hint the screen gives of the hour, and only to a player who has studied it.

### D12. Food

`iguana_raw` copies raw hutía's rule: 20 hunger, a 30% chance of poison that takes 20 health over 30 s, 2 s to eat. It cooks into the existing `iguana_cooked` (35) in 25 s, and the pot reads it as `carne`. The bestiary's "food 30" and the item list's cooked 35 are read as the review did: one is raw, one cooked. The snare does not catch it overnight: it sleeps in the rock and does not wander onto traps.

### D13. Run bot

`_evade` adds a PASSIVE_FLEE creature with damage to the pinchers it steps away from, but only while it is at BAY. It never hunts one (as with hutías). The bot table gains `--posts-off=<creature id,...>`, which leaves those creatures' post rules out, so the keys' bands can be measured with and without iguanas on the same seeds.

## References

- **Shattered Pixel Dungeon**, `actors/mobs/Mob.java`, class `Fleeing`, `act` and `nowhereToRun`: a fleeing mob that cannot get further turns to HUNTING if it sees its enemy, unless terrified. **Borrowed**: cornered → fights. **Rejected**: it then hunts like any mob. Ours stays where it is, bites only within reach and flees again as soon as it can.
- **Brogue CE**, `Monsters.c`, the fleeing branch of `monstersTurn`: when `nextStep` over the safety map finds no way, the monster attacks an adjacent target ("attack the player if cornered"). **Borrowed**: a bite only when there is no way out, and only on someone beside it.
- **DCSS**, `mon-behv.cc`, `ME_CORNERED` and `BEH_CORNERED`: the first time cornered, a fleeing monster pauses a turn hoping a way opens. Cornered again, it turns to fight. If it has moved since, it resumes fleeing. **Borrowed**: the pause before fighting (our 0.3 s) and the return to flight when a step opens. `dat/mons/iguana.yaml` (a bite, `cold_blood`: cold slows it) is where its pace hangs on the temperature. **Changed**: we tie the iguana's slowness to the noon hour, as the bestiary says.
- **Don't Starve Together**, wiki pages *Rabbit* and *Grass Gekko*: small shy animals that bolt from a player who comes near, caught with a trap or by cutting them off. **Borrowed**: shy prey that bolts by distance (already the hutía's). **Rejected**: none of them has a side it cannot see, an hour when it is slow or a bite when cornered. Those three come from the bestiary's counter, not from DST.
- No reference game has creatures that face a way and see less behind. The roguelikes are turn-based on grids with no facing, and DST notices by radius. The facing comes from the bestiary's "approach from behind".

## Risks / Trade-offs

- **The noon band is narrow (6 px).** A walker reaches it in 0.09 s, so the natural approach is a crouch-walk. If playtests find it fiddly, raise `midday_factor`'s effect (say 0.4) in data.
- **An iguana cornered by someone walking past** bites them once or twice (8 each). That is the bestiary's danger. The bot steps away from one at bay.
- **The storm key's creatures.** `docs/ISLANDS.md` said "no creatures", but every cay's posts already stood a crab nest, gulls and a stray dog there; it now names them and the iguanas, the key's first creatures of its own. During the hurricane an iguana keeps to its rock, and the wind pushes only players.
- **Bands** move only through bites and the bot's detours. Measured below.

## Bands

Measured 2026-12-14 in a frozen worktree at 06b62999 (logs `/tmp/iguana_bands`), the run bot table with `--policies=attentive --sight=11` (careful: nothing carried), one lane heading for each key (`--heading=rock_colony+main`, `--heading=storm_family+main`). Rock seeds are the first 40 that offer the rocky key at island 4 (1, 2, 4–7, 9–17, 19, 20, 22–24, 26, 28–35, 38, 39, 42, 45, 46, 48–50, 52, 55, 58); storm seeds 1–40. I = with iguanas, O = the same seeds with `--posts-off=iguana`.

| Lane | Rocky key | Storm key | Target |
|---|---|---|---|
| Careful, 1 player, I | 23/40 (58%) | 16/40 (40%) | 35–55% |
| Careful, 1 player, O | 23/40 | 16/40 | |
| Careful, 4 players, I (10 seeds) | 6/10 | 4/10 | 35–55% |
| Veteran (`--meta=0`), 1 player, I | 20/40 (50%) | 23/40 (58%) | at most 65% |
| Novice, 1 player, I (20 seeds) | 0/20 | 0/20 | at most 15% |

- **With against without:** every one of the 80 paired careful seeds ended the same way, win or loss and cause (rock: 10 thirst, 5 drowning, 1 the rock, 1 hunger in both; storm: 17 thirst, 6 drowning, 1 boa in both), on the same path. The careful bot reached the rocky key on 35 seeds and the storm key on 29. No death and no loss cause names the iguana in any lane, novice included.
- **No tune.** The iguana changes no outcome. The rocky path's careful lane is one seed over 55% with and without iguanas, as its standard was in `la-cantera`'s round 1 (S 24/40): a note for the next rebalance, not this change's. The four-player rock lane (6/10) is ten seeds.
