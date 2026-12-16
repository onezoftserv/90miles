# Design: los-ratones

## Context

See proposal.md for why. The pieces this builds on:

- **The land crab** (`creatures/land_crab.tres`, brain `NightThief`, creatures-ai "Land crab night theft"):
  - It comes out at night only (`active_phases`), takes one food item lying on the ground every 60 s (`steal_interval_s`, `steal_from` GROUND, `steal_item_tags` FOOD) and runs off for 10 s with it.
  - It never steps into a fire's light (`can_stand`), and runs out of it.
  - It pinches a player who stays next to it, at most `ThreatTuning.thief_bites` (3) times in its life, and calls its pack to chase (creature-tells).
  - It roams the whole beach (its wander picks a goal round where it is).
- **Creature posts** (`CreaturePosts`, `creature_posts.tres`, creatures-ai "Posts rolled per island" and "Posts round a POI") stand a creature at a cell after the island is built, with its `nest` at that cell. Every rule rolls on every island in table order, so a rule appended last moves no other post.
- **The freighter's hull** (`el-carguero`, chain `wreck_freighter`, POI `casco_carguero`): a 3×3 camp drawn under the hull, and within 4 tiles of it the galley (the caldero, 3 tins of canned food, 8 nails), the camp's cloth and rope and the captain's binoculars.
- **A creature's own interaction** (`CreatureHandle`, `Creature.shoo`): an INTERACT counter makes the creature interactable within its radius (shoo a gull, catch a hutía); its brain's `shoo` decides what happens. `CreatureCounterData.item_ids` existed for the Feeding counters and was not read for INTERACT.

## Goals / Non-Goals

**Goals:**

- BESTIARY row 31 as built: rats in the hull, day and night, stealing food; sealed food is safe; the galley pot is a rat trap.
- A price on the hull's camp as a larder that a player pays with care (tins, the pack, a fire, the pot), not with much health.
- No new brain and no other island's posts moving.

**Non-Goals:**

- Rats inside the hull (an interior). The hull is drawn art over a camp, so "indoors" is the camp and the galley around it.
- Rats on any other island, on the raft or at sea.
- Rats that take from a player's inventory, or from a sealed bundle (`jaba amarrada`, which is not food).
- Loot from a trapped rat, cooking rats, or a rat that breeds back.

## Decisions

**D1. A posts row, appended last.** In `creature_posts.tres`, after the garden gulls' row: `rata`, chance 1, from island 2, chains `wreck_freighter` only, count 3–4, within 4 tiles of `casco_carguero`, on scrub, beach, dune or rock, at least 6 tiles walked from the landing, clear of anything that stands by 1 tile. The four tests that pin the end of the table (`test_la_cantera`, `test_la_jauria`, `test_la_desembocadura`, `test_las_gaviotas`) gain `rata` with a dated comment; the gulls' test now finds its own row.

**D2. The night thief, day and night.** No new brain. `rata.tres` names no `active_phases` or `despawn_phases`, so the posted rats stay for the whole stay. Its numbers: 3 health, speed 5, steal every 30 s (the crab: 60), one item, flee after a theft, a nip of 3 once a second (the crab's pinch: 5), leash 4 tiles, a pack call of 1 within 3 tiles. With `thief_bites` 3, four rats can take 36 health at most over a whole stay, and only from a player who keeps standing next to them.

**D3. Sealed food.** `CreatureData.spared_item_ids`: food ids a thief never takes, whatever their tags. The rat spares `canned_food`. The night thief skips them when it picks a stash. The galley's tins stay where they lie.

**D4. A thief that keeps to its nest.** `prowl_tiles` (already on `CreatureData`, 0 on the crab) now also means, for the night thief: it wanders round its nest, at most that many tiles off, and seeks food only within that many tiles of its nest. The rat's is 6: the camp, the galley and the beach in front of the hull, not the whole reef.

**D5. The pot.** The rat's INTERACT counter names `item_ids` `[caldero]`, response REMOVE, radius 1.5, with `interact_hold_s` 1 and the prompt `trap_rat`. A counter that names items now needs one of them in the interacting player's hand (`ToolVerbs.held_item`), both for the prompt (`CreatureHandle.usable_by`, through `CreatureHandle.holds_for`) and on the host (`Creature.shoo`). No shipped creature had an INTERACT counter with items, so nothing else changes. The night thief's `shoo`: when the counter's response is REMOVE, the rat is caught, what it carried goes to that player's inventory (the rest falls where it was), its interaction switches off and it is freed. The caldero is not spent and stays in hand.

**D6. Network and solo.** Creatures are the host's and reach every peer by the creature sync; a freed rat leaves every screen, and a pick-up's count reaches every peer by `CountSync`. The prompt is computed on each peer from that peer's own held item. Solo needs nothing more: one player traps alone, and food in tins, in the pack or by a fire is safe.

**D7. Words and art.** Album: "Ratones en el barco. Aquí la comida no se deja tirá." / "Rats in the hull. Nobody leaves food lying here." Codex and hint: food in tins or tied up in the bundle; the galley's caldero is the best rat trap. A libreta note (apunte) for the rat. A hand-drawn 16×16 sheet of 8 frames (idle, scurry, carrying food, the nip) in master palette colours, rimmed by `creatures.py`, recipe in `creature_sheets.json`.

**D8. Bands.** The careful run bot heading the shipwreck reef (`--heading=wreck_freighter`), this tree against the same tree with the rats stood down (`--posts-off=rata`), the same seeds:
- One player, seeds 1–20: 17/20 → 17/20 (85%). The bot reached the shipwreck reef on 12 runs; every run took the same path to the same end.
- Four players, seeds 1–10: 6/10 → 5/10. The bot reached it on 5 runs. One parted: seed 6 stayed 76 s longer on the shipwreck reef with the rats and then lost to thirst on the final sandbar, where without them it won.
- No run ended to a rat, and no script error in any log. The run bot has no rule for rats: it does not trap them, and it keeps its food in its pack, which they never take. Nothing tuned.

**D9. References.**
- **Don't Starve Together**, *Moleworm* (wiki): a pest that comes out of its burrow and carries off minerals left lying on the ground. **Borrowed:** a thief tied to a place, that only takes what is left lying, so the counter is putting things away. **Rejected:** a burrow it hides its haul in (ours carries one item and drops it when caught).
- **Don't Starve Together**, *Splumonkey* (wiki): a cave monkey that picks up items lying on the ground and runs off with them. **Borrowed:** theft of what lies on the ground, by a creature that lives where the player camps. **Rejected:** stealing from the player's hands, and its thrown filth.
- **Brogue CE**, `Combat.c` `specialHit()` with `MA_HIT_STEAL_FLEE` (the monkey): steals one item and flees, and killing it gets the item back. **Borrowed:** what the rat carried comes back when it is caught. **Rejected:** taking from the pack.

## Risks / Trade-offs

- **The hull camp is where players sleep, and rats nip.** A player asleep next to a rat is nipped up to three times by that rat. → The nip is 3, so four rats can take 36 health over the whole stay, and the bands (D8) lost no run to one; a fire at the camp keeps them out of its light; the pot removes them.
- **Rats and the galley.** The caldero lies among the rats; the tins they cannot take. → The trap is in the room; a player who picks up the caldero can clear the hull.
- **A prowl that ends inside a fire's light.** A rat whose nest is lit keeps outside the light at its edge. → `can_stand` already keeps it out; the test checks it never enters.
