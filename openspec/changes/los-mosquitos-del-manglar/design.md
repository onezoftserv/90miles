# Design: los-mosquitos-del-manglar

## Context

See proposal.md for why. The pieces this builds on:

- **The mosquito cloud** (`creatures/mosquitos.tres`, `la-plaga`).
  - Brain `GasCloud` (`scripts/ai/gas_cloud.gd`): it never moves and never strikes. While a player stands within `area_radius_tiles` (3), out of the water and not under a lit fire's light (its SMOKE counter), each METER_ADD aura effect is applied per second: −0.5 energy and −0.5 Ánimo, never health.
  - One spawn rule today: context ISLAND, families SANDBAR, COAST and REEF, phase DUSK, terrain SCRUB, count 1–2, chance 1, not hostile. It rolls from the island's shared dice (`world.rng`). `despawn_phases` NIGHT.
  - It is fire-shy (a FIRE_LIGHT → DISPERSE counter). `CreatureSpawner._count` halves its count while any fire burns, with integer division. `check_fires` sends half the living ones away when a fire is lit, rounding down.
- **The spawner** (`scripts/ai/creature_spawner.gd`, host only). `_spawn_rules(phase)` runs every creature's matching rules when a phase begins and nothing of that rule is alive.
  - `_matches` checks families, island indices, chain ids and phases.
  - `_dice_for` gives a patrol its stream, a rule with `own_dice` the creature's own stream (`own_stream`: the run seed, the island's layout id and the creature id), and anything else the island's shared stream.
  - A rule with `poi_ids` is placed by `poi_spots`, which draws no dice. It takes the cells within 6 tiles of each named POI's anchor that have one of the rule's terrains, nearest first (the anchor alone when the rule names no terrain). This is `el-viejo`'s crocodile beside the skiff.
- **The hammock** (`pois/hamaca_dura.tres`, `el-manglar`). A guaranteed POI on both looks of the mangrove (the river mouth only changes the signature POI and the painter). Its anchor stands on HAMMOCK ground, the hardwood patch of 30–45 cells on the key's high ground. It is the only inland ground that takes the fire, the still and the rain catcher, and the roots take no building. Its loot: 2 hardwood, 2 dry grass, a rope.
- **Dusk** is 60 s of the 720 s day (`DayClock.DUSK_START_S` 360 to `NIGHT_START_S` 420). A whole dusk inside a cloud costs 30 energy and 30 Ánimo.
- **The run bot** (`tests/helpers/run_bot.gd`) has no rule for clouds anywhere.

## Goals / Non-Goals

**Goals:**

- The doc's "mosquitoes at dusk" at the hammock, as the data row `la-plaga` promised.
- A choice at sundown on the mangrove: a fire at the camp, the water, or somewhere off the hammock.
- Nothing else moves: no other creature's roll on the mangrove, and no other island's clouds.

**Non-Goals:**

- Clouds over the roots or the channels' banks.
- A cloud that drifts with the wind. `la-plaga` ruled that out: a moving area would need its own sync.
- Smoke from green leaves as its own fire. Any lit fire's light is the smoke, as `la-plaga` built it.
- New numbers for the cloud. It is the same creature with the same bites.

## Decisions

**D1. One cloud, over the hammock only.**
- The rule names the hammock POI (`poi_ids` `hamaca_dura`) and HAMMOCK ground, count 1. `poi_spots` puts it on the hammock cell nearest the anchor, which is the anchor itself (the POI's anchor terrain is HAMMOCK).
- **What it covers.** The anchor is where the POI stands (the old hammock between two mahoganies, its loot laid within 4 tiles), not the middle of the hammock. On seeds 1–10 of both looks at index 3, the cloud's 3 tiles cover 5 to 26 of the hammock's 30 to 45 cells: 285 of 764 in all, about a third (`test_los_mosquitos_del_manglar.gd` prints them). So the camp's heart is bitten and its far side is not: walking off to the far side of the hammock is one more way out, and the party has to know where the cloud stands to use it.
- **Why the hammock.** `docs/ISLANDS.md` puts the mosquitoes on the hammock's row. It is the camp the party chooses, so the cloud is a cost of camping there at dusk, with a way out: light the fire the camp is for, step into a channel, or wait away from the old hammock's trees (the hammock's far side or the roots).
- **Why one.** The cloud is fire-shy, and the spawner halves a fire-shy count while any fire burns. With 1, a fire burning when dusk begins means no cloud: "light the fire first" is the counter the bestiary gives ("smoke fire"). With 2, the two would stand on neighbouring cells, and a player between them would be bitten twice over (1 energy and 1 Ánimo a second).
- **Alternatives rejected:**
  - A cloud in the middle of the hammock, or one wide enough to cover all of it. The spot would need a new placement in the spawner, and the radius is the creature's own (the brush clouds share it); this change is the data row `la-plaga` promised.
  - Clouds over the roots (MANGROVE ground, scattered). The roots are half speed and cover most of the key, so a cloud there is a toll with no choice in it. The bestiary's "mangrove tiles" is met by the hammock, the mangrove's one dry ground.
  - Adding MANGROVE to the first rule's families. Its terrain is SCRUB, which the mangrove key has almost none of (its biome is roots, a little hammock and beach), and it rolls from the shared dice. That would move every later roll on the key.

**D2. The mosquitoes' own dice (`own_dice`).**
- The new rule rolls its count from `CreatureSpawner.own_stream` (the run seed, the layout id, `mosquitos`), and `poi_spots` draws nothing. So the shared stream every other creature on the mangrove draws from is untouched: the land crabs, the bull shark of the river mouth and any later creature keep their rolls.
- The first rule keeps the shared dice, so the sandbar, the coast cay and the reef are as they were.

**D3. The existing counters, unchanged.**
- The water and a fire's light keep the cloud off a player, and it never hurts health. Night removes it (`despawn_phases`).
- A fire burning when dusk begins halves 1 to 0, so no cloud rises. A fire lit during dusk sends away half of one, which is none, and the fire's light protects whoever stands by it. This is what `la-plaga` built for every cloud.
- The host spawns it and every client receives it, as with any creature. Each player's meters are bitten on the host, so one player and a party meet the same cloud.

**D4. Run bot: none unless the bands say so.**
- The bot has no cloud rule on any island, and the brush clouds are already in its bands. Standing in the hammock's cloud for a whole dusk would cost it 30 energy and 30 Ánimo.
- The paired bands (D5) measure it. A rule (step off the hammock at dusk, or stand by a lit fire) is added only if a band leaves its target.
- **Outcome: none added.** No band moved (D5): on these seeds the bot was never in the cloud.

**D5. Bands.** Before: this branch's base, the feathers' tree (`las-plumas` on main with the radio and the crossing fauna). After: this change. Same seeds, paired: the shipped journey (careful 20, four players 10) and a `--heading=mangrove_maze` lane (careful 20, four players 10).
- Targets: careful 35–55%, four players 35–55%, veteran ≤65%, novice ≤15%.
- The mangrove's layouts and other creatures do not move (D2), so a difference is the cloud's.
- **Measured:** all 60 paired runs are the same run before and after, win or loss and cause alike.

  | Lane | Before | After |
  | --- | --- | --- |
  | Shipped journey, careful (seeds 1–20) | 9/20 (45%) | 9/20 |
  | Shipped journey, four players (seeds 1–10) | 4/10 (40%) | 4/10 |
  | Heading the mangrove, careful (seeds 1–20) | 10/20 | 10/20 |
  | Heading the mangrove, four players (seeds 1–10) | 2/10 | 2/10 |

- **Why nothing moved.** A probe on the mangrove heading's careful lane (the bot's step logging every mosquito cloud and the nearest player; not committed) found dusk falling during a mangrove stay on 2 of the 20 seeds (9 and 20). The hammock's cloud rose both times, and the bot was 19 and 31 tiles away from it and never bitten: it leaves most mangroves before dusk, and was not by the old hammock when it stayed. The shipped lanes are inside their bands on this base; the heading lanes are paired checks, not targets.

**References** (ideas only, no code or data taken):
- Brogue CE: `Globals.c`, the bog (`MUD`) that puffs swamp gas (`DF_METHANE_GAS_PUFF`) and the gas itself (`METHANE_GAS`); `Time.c` `updateEnvironment`, where gas lingers and thins. Borrowed: a pest tied to the swamp's own ground. Rejected: spreading and burning gas.
- DCSS: `cloud.cc` `manage_clouds`, `_dissipate_cloud`, `_cloud_dissipation_rate`. Borrowed: a cloud with a lifetime that works on whoever stands in it. Rejected: dissipation by rate; ours ends with the phase.
- Shattered Pixel Dungeon: `actors/blobs/Blob.java` `evolve`, `StenchGas.java`. Borrowed: an area effect applied each tick to whoever is inside. Rejected: the blob's diffusion.
- Don't Starve Together wiki, "Mosquito": marsh pests that come out around dusk and at night near the marsh's ponds. Borrowed: the idea of an evening pest that belongs to the wetland. Rejected: mosquitoes as creatures that feed, swell and can be killed.

## Risks / Trade-offs

- [A party that camps on the hammock at dusk loses energy and Ánimo it did not lose before] → That is the point, and the counters are cheap: the hammock lays dry grass and hardwood for a fire, and the channels are a few steps away. The bands measure the bot, which knows none of this.
- [A fire anywhere on the key, even on the beach, keeps the hammock's cloud from rising] → It is the existing fire-shy rule for every cloud and crab. Changing it would change the sandbar, the coast cay and the reef.
- [The hammock's anchor moves, so the cloud lands off the campsite] → `poi_spots` reads the POI's anchor on the built island, and the anchor stands on HAMMOCK ground (the POI's anchor terrain). The test checks the spot on generated mangroves of both looks.
- [The cloud covers only a third of the hammock, so a party that camps on its far side is never bitten] → Accepted: the camp's heart (the POI and its loot) is under it, and knowing where it stands is part of the choice. The bands measure whether it matters to the bot.

## Migration Plan

None: data only, no saved data. A run in progress meets the cloud from its next dusk on the mangrove.

## Open Questions

None.
