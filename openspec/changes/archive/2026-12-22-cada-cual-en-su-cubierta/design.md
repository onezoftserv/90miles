# Design: cada-cual-en-su-cubierta

## Context

The rats and the land crabs run one machine (`NightThief`): a pinch for whoever stays within 1.5 tiles for a second, a chase, then the nearest food, then a wander. El Tigre runs `PatrolCircleStrike`, whose `call_to` gives her a new home and a goal at her patrol speed.

Measured with a throwaway tour of the reef (solo, fresh on landing: galley, chest, three dives, the outboard to the raft), before and after, the same seeds:

| Seed | Rat bites | Health at the raft | El Tigre at the third dive |
|---|---|---|---|
| 1 | 11 → 0 | 67 → 100 | 41 → 33 tiles off |
| 3 (she starts 13 to 16 tiles off) | 12 → 1 | 64 → 29 (one strike) | circling → strikes |
| 6 | 11 → 4 | 67 → 88 | 59 → 47 |
| 8 | 12 → 0 | 64 → 100 | 9 → 6 |
| 10 (night) | 6 → 3 | dead by the bow → 26 | 8 → 6 |
| 12 (night) | 10 → 4 | 35 → 58 | 59 → 38 |
| 14 (night) | 6 → 0 | 27 → 85 | 54 → 29 |
| 15 | 9 → 0 | 73 → 100 | 8 → circling |

The tour walks straight through whatever comes, and dives back to back; a player who looks gives up less. On the night seeds what is left is the crabs of the open shore, met while dragging a motor: that is the price of doing it by night.

## Decisions

**D1. Wary is a distance, not a fear.** `wary_tiles` (3 for the rat, 0 for the crab): after the pinch and the chase and before food or wandering, a thief with a player that near takes the step, away or to a side, that it can. With none it sits in its corner. So the only way to be bitten is to walk up to one and stay a second, which is what the codex says and what the pot needs: a rat next to you holds still, as before. Rejected: fewer bites or less damage, which would keep the wrong picture (rats at your heels) and only make it cheaper.

**D2. The food waits.** While somebody stands within three tiles the rat does not go for food either. A cook who drops food is robbed when they turn their back.

**D3. A crab does not climb iron.** `shunned_terrain` lists kinds of ground a thief never steps on; the land crab's are the sound and the rotten plate. It reads the ground from a land grid without them (`CreatureNav.land_without`, made once a list, following the tide as the land grid does), so its paths, its food and its chases agree. Rejected: tins spared by crabs too (it would make a tin safe on every island and move the balance there); a range for the crab's nose (the same). The camp in the bow is reef and open to the beach, so a crab may still walk in there: a fire is its answer, and the ship behind it is the shelter. The raid's crabs (`NightRaid`) follow their quarry aboard as before.

**D4. She hurries, she does not strike sooner.** `called_speed_mult` 2 (5 tiles a second) holds while she swims to the call or to a swimmer found on the way, and ends as she starts to circle. The circle's 6 to 9 seconds and the fin's tell are the fairness, and they stay. At twice her speed she is there for the third dive from up to some 40 tiles, and later from farther: diving fast is still a plan, diving with her fin already in sight is not. Three times was tried on paper: she would reach every diver by the second dive, on every seed, and the distance would mean nothing.

## Reference games

- **Brogue CE** (`Monsters.c`): `MONST_MAINTAINS_DISTANCE` keeps some monsters off the player as one flag any monster may have; `forbiddenFlagsForMonster` gives each kind the terrain it never enters, read by every path it takes. Borrowed: both as data on the creature, and the second read in one place. Rejected: distance kept by a ranged attacker; ours only wants to be left alone.
- **Shattered Pixel Dungeon** (`actors/mobs/Mob.java`, `beckon`; `levels/traps/AlarmTrap.java`): a noise sends every mob to a cell at its usual pace. Borrowed already as the call. Rejected: the usual pace, which on a map this wide arrives after the show.
- **DCSS** (`mon-flags.h`, `M_MAINTAIN_RANGE`; `mon-behv.cc`): the same distance, given up when cornered. Borrowed: with nowhere to go it holds its ground.
- **Don't Starve Together** (wiki, *Rabbit*, *Rabbit Hole*): a small animal that bolts as you come near and is back at your food when you leave. Borrowed as the feel, in our own words. Nothing else is taken.

## Risks

- The pot trap needs a rat within 1.5 tiles: now it has to be cornered, which a ship's rooms are good for.
- A player who wants no crabs at night can sit aboard. That is a fair use of a wreck; the norte's clock and the raids go on.
