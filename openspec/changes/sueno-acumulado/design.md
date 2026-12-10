# Design: sueno-acumulado

## Decisions

1. **Sleep is on the creature.** `Creature.asleep` (synced), `sleep_left_s` and `sleeps` (host). `Creature.advance` does not run the brain of a sleeper, so a sleeping shark neither moves nor strikes and no brain knows about sleep.
2. **The counters that existed carry it.** `CreatureCounterData` already had the `ITEM_FED` trigger, `item_ids`, `item_tags`, `duration_s`, `radius_tiles` and the `SLEEP` response. Only the repeat factor and the floor are new fields, on `CreatureData`.
3. **The prompt follows the hand.** creature.tscn's interactable is now a `CreatureHandle`: for a player whose item in hand the creature takes, the prompt is the feeding verb and the hold is a press; for anyone else it is the creature's own verb (kick, shoo, catch). The host's `Creature.shoo` tries `Feeding.feed` first, with the same rule, so prompt and host agree.
4. **Hand or reach by one rule, no flag.** A creature with a speed takes a SLEEP bait itself within the counter's radius (`Feeding.auto`, each host tick); one that stands still is handed it.
5. **Waking reuses the stir meter.** `StirData.only_asleep` lets the shark have a meter that runs only while it sleeps, so nothing about an awake shark changed.
6. **The raid waits.** `RaidDirector.step` returns while its nest sleeps in the WAITING stage. A raid already warned or out is not stopped by bait (the nest takes no bait unless QUIET).

## Reference games

`reference/` is not cloned in the container this was built in, so the roguelike names below are from knowledge of those code bases and were not re-read here; check them against `./tools/clone_references.sh` before relying on a detail. No code, data, numbers or text was copied from any of them, and nothing was taken from Don't Starve Together but the ideas, described in our own words.

- **Don't Starve Together** (wiki pages *Sleep*, *Pan Flute*, *Mandrake*, *Sleep Dart*). Creatures can be put to sleep, wake when struck, and big ones resist more each time. **Borrowed**: sleep as a tool against a threat, and that repeating it pays less. **Changed**: ours is bait in the hand, the price is a fish and a mushroom, and noise wakes instead of a hit. **Rejected**: sleeping creatures as free kills.
- **Shattered Pixel Dungeon** (`actors/buffs/MagicalSleep.java`, `items/potions/exotic/...`, `Mob.Sleeping`). **Borrowed**: a sleeper that noise near it wakes. **Rejected**: guaranteed sneak attacks on sleepers.
- **Brogue CE** (`Monsters.c`: `MONSTER_SLEEPING`, `wakeUp`; the "dormant" and stealth-range rules). **Borrowed**: moving quietly past a sleeper is a real option. **Rejected**: nothing else.
- **DCSS** (`mon-behv.cc`: `BEH_SLEEP`; `shout.cc`: `noisy()` waking sleepers; hexes that weaken on repeat through willpower). **Borrowed**: noise as the thing that wakes, with a radius. **Rejected**: a resistance roll; ours is a fixed share per repeat that the player can learn.

## Risks

- 240 s of a sleeping nest skips most of a night's raid window for one fish and one mushroom. The second use on the same nest buys 144 s, the third 86 s; the raid still comes when it wakes. Review after playing.
