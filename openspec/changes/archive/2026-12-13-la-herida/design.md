# Design: la-herida

## Context

`Pelea.swing` (la-pelea) lands a hit through `Creature.struck(amount, by)`, which takes `health_left`, flashes every peer (`hit_serial`), wakes a sleeper and tells the brain (`on_struck`), or kills (`_die`: loot, `RunRecord.count_kill`, the puff, the feat). `ItemData.hit_effects` (content-batch-4) is read by nothing; the broken bottle's holds one `APPLY_STATUS` BLEEDING, target USE_TARGET, 10 s. Creature health: hutía and picúa 4, crabs 6, moray 20, reef shark 60, the tiger 300.

## Decisions

### D1. Which hit effects land on a creature
`Pelea.wound(weapon, creature)` runs after a hit that did not kill. For each `APPLY_STATUS` effect of the weapon whose status has a rate in `PeleaTuning.creature_drain_per_s` (only BLEEDING: 1.0), the creature is cut for the effect's `duration_s` at that rate. Every other effect is a player's and is skipped. `chance` and `conditions` are not read: no weapon has either, and conditions speak of players. Data decides: a future weapon that poisons a creature needs only a POISON rate in the tuning.

### D2. A cut keeps the longer time
`Creature.cut(seconds, per_s)`: `bleed_left_s = max(bleed_left_s, seconds)`, `bleed_per_s = max(bleed_per_s, per_s)`. Nothing adds up (D-ref: SPD `Bleeding.set` keeps the larger level; Brogue's `addPoison` adds, rejected).

### D3. Bleeding runs under everything
`Creature.advance` (host) bleeds first, before the tangled and asleep returns: a creature in a net or asleep still bleeds. A boss bleeds too (its synced `health_left` moves its bar). The brain is never told: the creature turned on its attacker when the blow landed, and a drip is no new blow. No flash for a drip.

### D4. Death by bleeding is a kill
At no health left the bleeding calls the same `_die()` as a blow: loot and anything stolen land where it is, the run counts the kill, every peer sees the puff, the feat line is written. It dies once (`slain`).

### D5. Every peer sees it drip
`Creature.bleeding` (bool, synced like `tangled`) follows `bleed_left_s > 0`. `BleedDrops`, a drawing child of every creature like `HitFlash`, draws a red drop (master palette red #ac3232, 1x2 px) falling 4 px under the creature every 0.4 s while it bleeds, its x set by the drop's count so two drops do not overlap. Drawing only; a joiner reads the synced bit.

### D6. The bot
`RunBot` swings what it holds; nothing changes in it. Measured against la-medida's bands (tasks 3.3).

## Reference games
- **Shattered Pixel Dungeon:** `Bleeding` (actors/buffs/Bleeding.java): `set` keeps the larger of the old and new level, `act` deals the level as damage each turn and decays it. Borrowed: a new cut never adds up (D2). Rejected: the random decay (a fixed time is readable on a 10 s cut).
- **Brogue CE:** `addPoison` (Combat.c) adds duration and concentration, so poison stacks, and flashes the monster in the poison colour. Rejected: stacking (call 2). Borrowed: the colour cue, as drops (D5).
- **DCSS:** `monster::apply_enchantment` (mon-ench.cc) hurts a poisoned monster each turn with `hurt(me.agent(), ...)`, so a death by poison is a kill by its agent. Borrowed: a death by bleeding is a kill (D4); the run counts kills, not who made them, so the agent is not kept.
- **Don't Starve Together** (wiki "Burning"): a burning mob keeps taking damage until the fire goes out and can die of it, its loot dropped where it falls. Borrowed: damage over time that kills and drops loot (D3-D4). Nothing else taken.

## Risks
- A cut creature that flees and dies far away drops its loot where nobody looks. Accepted: it is where it died, as in DST.
- The tiger (300) bleeds 10 a cut: the bottle stays a poor boss weapon, as it should.
