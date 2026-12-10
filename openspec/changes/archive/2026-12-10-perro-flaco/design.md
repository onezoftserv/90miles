# Design: perro-flaco

## Decisions

1. **A host-authoritative creature like any other.** It is spawned through the session, ticked by the host's brain, and synced by the creature's synchronizer. Its owner, its meal and its hunger are host state; clients get its position, facing, state and `voice_serial`.
2. **Threats are read from data that exists.** `CreatureWorld.threats` lists the awake creatures with a `scare_radius_tiles`, the same field the wildlife scatters by, so the dog and the gulls agree on what a threat is and the dog is always earlier by its `hearing_radius_tiles`. No threat was edited.
3. **The bark is a count, not an event.** `Creature.voice_serial` grows by one per bark and is synced; `CreatureMood` draws a bark when it changes. A joiner sees no stale bark (the first value read is taken as seen).
4. **Giving the owner away is one call.** `WorldEvents.make_noise(position, radius, &"bark")`. `PatrolRoute` already raises an alert for a noise at least its `noise_alert_min_radius_tiles` wide within that radius. No patrol code changed. The fisherman's dog and the nests ignore the source `bark`.
5. **Feeding is sueno-acumulado's hand-over** with a counter whose response is not SLEEP: `Feeding.feed` asks the brain (`CreatureBrain.fed`), and only a brain that takes it uses the food up.
6. **No raft.** A dog on the crossing needs a rider state, a deck cell, sync in the crossing snapshot and a rule for every beat. It walks to the waterline and waits.

## Reference games

`reference/` is not cloned in the container this was built in, so the roguelike names below are from knowledge of those code bases and were not re-read here; check them against `./tools/clone_references.sh` before relying on a detail. No code, data, numbers or text was copied from any of them, and nothing was taken from Don't Starve Together but the ideas, described in our own words.

- **Don't Starve Together** (wiki pages *Pig*, *Befriending*, *Chester*, *Critters*; `docs/REFERENCE_DST.md`). A creature given food follows the giver for a time that food buys, and leaves when it runs out. **Borrowed**: loyalty bought with food on a timer, anyone may buy it. **Changed**: ours does not fight or carry; what it gives is a warning with a direction, and what it costs besides food is being heard. **Rejected**: followers as fighters and as storage.
- **Don't Starve Together** (wiki pages *Hound*, *Hound attack* warning sounds). The attack is announced by distant sound before it arrives. **Borrowed**: a warning that comes ahead of the threat. **Changed**: ours comes from a companion the player chose to keep, and points.
- **Shattered Pixel Dungeon** (`actors/mobs/npcs/` allies, `actors/buffs/Corruption.java`; `Mob.Alignment.ALLY`). **Borrowed**: nothing mechanical; an ally that follows by pathing to the hero each turn. **Rejected**: allies that attack.
- **Brogue CE** (`Monsters.c`: `becomeAllyWith`, `MA_...` ally following, captives freed to follow). **Borrowed**: a follower keeps near and waits where it cannot go. **Rejected**: allies levelling up.
- **DCSS** (`shout.cc`: a monster's shout as noise that wakes others; `mon-behv.cc` friendly followers). **Borrowed**: a friendly creature's noise is still noise to everyone who can hear. **Rejected**: nothing else.

## Risks

- A dog beside a careless player near a boat is worse than no dog. The first bark at a boat is out of the boat's hearing by 4 tiles; that margin is the tuning knob (`hearing_radius_tiles` against `emitted_noise_radius_tiles`).
- 180 s a meal is one coconut every three minutes while it follows. Review after playing.
