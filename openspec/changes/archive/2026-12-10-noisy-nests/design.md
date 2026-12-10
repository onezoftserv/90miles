# Design: noisy-nests

## Decisions

1. **The meter belongs to the creature, not to a brain.** `Creature.advance` ticks `Stir` for any creature whose data has `stir`, before and whether or not it has a brain, so the colony and the tied dog need no state machine (`Behavior.NONE`) and the nest keeps its own. A brain can say it is past stirring (`CreatureBrain.can_stir`; `Nest`: only while QUIET).
2. **One synced int.** `Creature.stir_level` rides the creature's synchronizer with position and state. A client never runs a meter.
3. **Movement is what the host sees.** A body counts as moving when the host's position for it changed since the last tick; its `movement_state` picks the gain. Nothing a client reports is read.
4. **A swarm is spawn plus noise, both through seams that exist.** The called creatures come out through `CreatureWorld.spawn_creature` (the session's spawner, as a squad lands) on the dry cells round the caller (`Stir.call_out`), and the noise goes out through `WorldEvents.make_noise`, which `PatrolRoute` already listens to. No patrol code changed.
5. **Called raiders are the caller's to clean up.** `Stir` calls them home when the swarm ends and removes each one that got home (or all, 30 s later). The night raid's director never sees them. el-rastro's ambush uses the same three functions.
6. **`CreatureMood` is one more look node of creature.tscn**, in `art_view`: it draws the steps, and the creatures that have no sprite frames from `CreatureData.drawn_shape`.
7. **Posts are a placer, not spawn rules.** `CreaturePosts` rolls each row of `creature_posts.tres` once per island from sha256("<run seed>|<layout id>|posts"), picks a free land cell clear of everything that stands on the island and of the crab nest, and spawns through the session. Every row rolls whether or not it applies, so adding a row never moves another row's roll.

## Reference games

`reference/` is not cloned in the container this was built in, so the roguelike names below are from knowledge of those code bases and were not re-read here; check them against `./tools/clone_references.sh` before relying on a detail. No code, data, numbers or text was copied from any of them, and nothing was taken from Don't Starve Together but the ideas, described in our own words.

- **Don't Starve Together** (wiki pages *Tallbird Nest*, *Spider Den*, *Beehive*, *Pig Guard*; `docs/REFERENCE_DST.md`). A nest is a thing in the world you can see, whose owners come out when you come too close or touch it. **Borrowed**: a visible, standing hazard with a radius whose creatures come for whoever set it off. **Changed**: ours fills in three drawn steps and drains, and crouching is free, so it is a stealth obstacle and never a fight; ours can also be a noise for the patrol instead of creatures. **Rejected**: nests as things to farm by killing what comes out (no combat here).
- **Shattered Pixel Dungeon** (`actors/mobs/Mob.java`: the `Sleeping` state's `detectionChance` against the hero's stealth; `items/scrolls/ScrollOfRage` waking a level). **Borrowed**: sneaking as a number the sleeper tests, and noise as something that wakes. **Rejected**: a per-turn dice roll; ours is a meter the player can watch.
- **Brogue CE** (`Monsters.c`: `awareOfTarget`, the stealth range that doubles when the player does not sneak; `wakeUp`). **Borrowed**: how you move changes how far you are noticed. **Rejected**: its all-or-nothing notice; ours shows two steps first.
- **DCSS** (`shout.cc`: `noisy()` and monsters that shout to bring others). **Borrowed**: a stirred thing makes a noise that brings something else (here, the patrol's attention). **Rejected**: noise that travels through walls by its own flood fill; ours is a plain radius on the bus that exists.

## Risks

- Two raid crabs by day on islands where the nest sits on the way to something. A walk never brings them; review after playing.
- A colony's scream within 12 tiles of the boat lands a squad. That is the point, and it is harsh on a small cay.
