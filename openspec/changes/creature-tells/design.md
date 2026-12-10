# Design: creature-tells

## Decisions

1. **Chase, give-up and pack call live in `CreatureBrain`.** `begin_chase`, `must_give_up`, `out_of_reach`, `start_give_up`, `give_up_step` and `join_chase` are on the base brain, so each machine only says when a chase starts and which of its states show the tell and the walk home. `NightRaid` (GIVE_UP, then its own RETREAT), `NightThief` (CHASE, GIVE_UP, HOME) and `PatrolCircleStrike` (GIVE_UP) use them. State ids are synced as ints, so the new states are appended.
2. **Out of reach is read from the data's domains.** A creature with no water domain cannot reach a player in water or swimming; one with only water domains cannot reach a cell that is not open on its water grid (`keep_off_shore_tiles`). A flyer is never out of reach. No per-creature code.
3. **The pack is found through a `creatures` group** (`Creature.GROUP`, `CreatureWorld.pack_of`): same data id, same world, within the radius, nearest first. The called brain decides (`join_chase`): a crab that is fleeing, carrying, resting or done with players says no. A joined creature does not call again.
4. **`Creature.windup` is synced state, not client timing.** The host's brain writes it every tick (`Creature.advance` clears it first), it rides the creature's synchronizer with position and state, and the drawing reads it. A client never times a hit. The crossing's shark has no ticking brain (it lives by `lifetime_s`), so `CreatureThreats.tick` writes its windup from the beat's time.
5. **The shark's tell does not move its strike.** The fin rises in the last `windup_s` of the circle only while the swimmer qualifies; the strike is still decided at the circle's end as before.
6. **`CreatureTell` is one more look node of creature.tscn**, in `art_view`, drawn with shapes over the creature (claws, fin, three dots) and a tint on the look's sprite. It plays the give-up sound only for a creature within half a screen of this peer's player.
7. **Wildlife is not creatures.** `WildlifeCritter` nodes are children of a `WildlifeView` under the island or the crossing, in `art_view`, never in the session's entities, never synced, with no interactable and no collision. The island's spots come from dice seeded by the layout id, so peers agree without talking; reaction waits are each peer's own.
8. **Threats are read, not announced.** The view lists every session creature whose data has a scare radius, the dinghy from the boat's `SquadLook`, and the crossing's synced `fins`. The host does nothing for it. The view reads its parent and session by field, never by class, because the island and crossing scenes hold its script (naming those classes loads in a ring; `DecorView` does the same).
9. **A scatter means a threat.** Players only make an animal sidestep (`shy_tiles`); only a threat's radius makes it leave. Otherwise the warning would be noise.

## Reference games

`reference/` is not cloned in the container this was built in, so the roguelike names below are from knowledge of those code bases and were not re-read here; check them against `./tools/clone_references.sh` before relying on a detail. No code, data or text was copied from any of them.

- **Don't Starve Together** (wiki pages, in our own words; see `docs/REFERENCE_DST.md` "Leashing and aggro", "Kiting", "Birds landing and scattering").
  - *Guides/Mob Killing Guide*, *Hound*: a chaser keeps its target only inside a range and drops it past that, and same-kind creatures nearby take up a target when one is provoked. **Borrowed**: the leash and the pack call as per-creature data. **Changed**: ours gives up with a drawn tell and a sound and walks home, and the leash is on the creature's own ground. **Rejected for now**: fleeing when hurt (no combat here).
  - *Guides/Mob Killing Guide* (kiting): most hits have a windup the player can read and step away from. **Borrowed**: a tell before every hit. **Changed**: ours is generous (0.6 to 1 s) and synced as a number, because a remote creature is seen through 10 Hz interpolation.
  - *Birds*, *Crow/DST*: birds leave when something comes close. **Borrowed**: wildlife that lifts when approached. **Changed**: ours leaves only for threats, away from them, so it warns; a player only makes it sidestep. Ours never drops anything, is never caught and is not simulated. The study's "epic scare" idea (animals panic when a giant comes) is the same thought applied to our patrols, sharks and raids.
- **Shattered Pixel Dungeon** (`actors/mobs/Mob.java`: the `Hunting`, `Wandering` and `Fleeing` states; `Mob.aggro`). A hunter that loses its target goes back to wandering toward the last place it knew. **Borrowed**: giving up is a state of its own with a way home. **Rejected**: its turn-based "lose the target when out of view" rule; ours is distance and ground.
- **Brogue CE** (`Monsters.c`: `updateMonsterState`, `monstersTurn`, `wakeUp`). Waking one monster wakes its group. **Borrowed**: the pack call. **Rejected**: its scent tracking, which never gives up while a trail lasts.
- **DCSS** (`mon-behv.cc`: `handle_behaviour` with its foe memory; `shout.cc`: monster shouts that alert others). **Borrowed**: a memory that runs out, shown to the player; a call that brings neighbours. **Rejected**: noise as the carrier of the call (our noise bus belongs to the patrol; a pack call here is a plain radius).

## Risks

- A raid is easier for a player who uses the water well: the raiders go home and come back instead of waiting at the waterline. The raid's length and bite caps are unchanged. Review after playing (proposal, call 2).
- Seven sand crabs and five gulls are drawn with the thief's and the gull's frames. The crab is half size and sand-tinted; the gull is only slightly tinted, and stands on the sand where the thieving gulls sit in palms.
