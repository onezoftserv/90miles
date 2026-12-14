# Design: la-jutia

## Context

`el-lazo` built the overnight traps: the host's `TrapKeeper` notes the creatures of a set trap's `trap_catches` that stand within `trap_reach_tiles` (8) during the night. At dawn a trap that lay through 60 s of night and noted something catches one noted creature on `trap_chance` (0.5) times its setter's Pesca luck. The creature's loot is laid beside the trap with a 1 s take hold, and the catch wears the trap once. The catch is picked by a second roll in the list's order. The snare and the net both list only `land_crab`. The hutía (`creatures/hutia.tres`) lives in the *monte* set piece's scrub, is caught at once by hand with the net or the snare in hand, and drops `hutia_raw`. A pick-up with a hold whose item is in `PracticaTuning.trap_catches` is Pesca practice (`WorldItem`). A creature's death loot is laid with no hold, so it is never practice.

## Goals / Non-Goals

**Goals:**
- A snare set by the hutías' scrub catches one overnight, by `el-lazo`'s rules, with no new rule.
- Its catch is Pesca practice, as a crab's is.

**Non-Goals:**
- The iguana (no creature exists yet), new trap kinds, bait for the snare, or the hutía's behaviour at night.
- Removing the caught creature from the island: `el-lazo` lays the loot and leaves the crab where it is ("nothing is invented", only nothing removed), and the hutía follows the same rule.

## Reference study

- **Don't Starve Together**, wiki pages *Trap* and *Rabbit*: one ground trap catches several kinds of small creature that wander onto it, the rabbit first. Borrowed: one snare, a short list of small game it holds.
- **DCSS**, `monster::trap_in_net` and `trap_def::trigger` (traps.cc): a net holds any monster that walks into it, its size aside. Rejected: our traps catch a listed set of creatures, so a trap never catches a shark or a soldier.
- **Brogue CE**, `NET_TRAP` (Globals.c) sprung in `applyInstantTileEffectsToCreature` (Time.c): any creature that steps on the plate is netted. Rejected for the same reason.
- **Shattered Pixel Dungeon**, `levels/traps/GrippingTrap.java` `activate`: it grips whatever stands on it. Rejected likewise. `el-lazo`'s wear per catch already follows SPD's "spent by what it does".

## Decisions

### D1. The hutía joins the snare's list, after the crab
`items/snare.tres` `trap_catches` becomes `[land_crab, hutia]`. The keeper already reads the list, so there is no script change. List order is the second roll's order (`int(roll × noted)`). With both noted, a low second roll is the crab and a high one the hutía.

### D2. The net stays a crab trap
A cast net laid flat on the sand tangles a crab's legs. A hutía runs over it. The net also keeps its three verbs as they are (a throw at a thief, a cast in the shallows, a set on the sand), and its catch list stays `[land_crab]`.

### D3. Raw hutía out of a trap is practice
`practica_tuning.tres` `trap_catches` adds `hutia_raw` beside `lobster` and `crab_raw`. A hutía caught by hand dies and drops its meat with no hold, so it stays no practice, like a crab killed with a weapon.

### D4. The hint
The hutía's album hint (`hint_es`, `hint_en`) adds one short sentence: a snare set at night by its scrub takes it too. It is said in the Cuban voice of the line before it.

### D5. The run bot
No change. The bot never holds a snare, so its runs and bands don't move.

## Numbers

None new: `el-lazo`'s `trap_reach_tiles` 8, `trap_min_night_s` 60, `trap_chance` 0.5, `trap_take_hold_s` 1.0 and `trap_wear` 1 hold for the hutía. Raw hutía is the hutía's existing loot (1).

## Risks / Trade-offs

- A party that finds the *monte* can set two snares by it and eat hutía on half the dawns. A snare has 10 uses, raw hutía can make a player sick until it is cooked, and the hutía can be caught by hand anyway. So this saves a chase and adds no new food. Accepted.
- A snare that noted a crab and a hutía catches only one. Accepted: one noose, one catch.
