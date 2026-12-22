# Design: la-moto

## Context

The patrol behavior (`PatrolRoute`, behavior PATROL_ROUTE, tag PATROL) is data-driven: a new `CreatureData` with a `PatrolData` part gets a loop round the island's hull, the water and smoke triggers, the chase at sea (`BoatChase`), the haul into `la_captura`, the vigilance levels and the el-acta stand-off with no new script. Three things kept a second patrol kind from fitting: `CreatureData.active_phases` was never read, so every patrol worked all day; every PATROL creature drew from the island's one patrol stream, so a new one would shift the launch's rolls; and the content check required a searchlight. The look always drew the launch.

## Decisions

1. **Off duty is "in port".** `PatrolRoute.on_duty(data, phase)` is true when the data names no phases or names this one. Off duty, `tick` takes the same branch as a squall (`patrols_in_port`): out of sight, no light, chase dropped, captives aboard taken away, and on coming back on duty the clock restarts at 0 so the horizon warning runs first. `launch_seen`, `LaunchSight._sees`, `PatrolCues._patrols` follow it. Reusing the squall path means no new synced state and nothing new for clients.
2. **Tania's forecast ignores phased patrols.** Her log times the launch; a boat that is in port half the day would make "Lancha en 1:20" wrong at dusk.
3. **Own dice, named in data.** `PatrolData.dice_stream` empty keeps the island stream; a name gives `CreatureSpawner.own_patrol_stream(run_seed, island, name)`, the same sha256 seeding with the name appended. The el-acta rule that a held patrol draws later and gets the same boats still holds per stream.
4. **No searchlight is a valid patrol.** The cone and range checks apply only when the patrol has searchlight phases. With range 0 an ALERT_LOCK breaks into the search at once, which is right for a boat that only sees swimmers it is chasing.
5. **Numbers from the bestiary.** Speed 8, 90 s loop, no light, spots swimmers. "Heard 20 tiles" is the existing motor swell (near 8, far 28 tiles), which already reaches past 20; no new audio range. 10 tiles of water sight (the launch has none by day beyond its spot rule) and 0.6 chance keep it from being on every coast cay.
6. **Hull art is data, art only.** `PatrolData.hull_frames` draws `idle`/`move` centred on the creature; the simulation never reads it.

## Reference games

- **Shattered Pixel Dungeon, `Piranha.java` (`act()`, and its `Wandering`/`Hunting` states building the distance map over `Dungeon.level.water`)** — borrowed: a fast hunter that lives on water only and treats a target it cannot reach by water as unseen. Here the jet-ski spots and chases only swimmers in open water; on land you are not its business.
- **Brogue CE, `Monsters.c` `monsterHiddenBySubmersion()`** — borrowed: a submerged creature is hidden from an observer who is not itself in deep water. Here, as with the launch, a diver breaks the jet-ski's chase.
- **DCSS, `mon-behv.cc` `handle_behaviour()` (the `patrolling` branch and `patrol_point`)** — already in the launch, kept: a patroller that loses its target goes back to its patrol. The jet-ski resumes its lap after its search.
- **Don't Starve Together, [Bee](https://dontstarve.wiki.gg/wiki/Bee)** — borrowed: a creature that works by day and goes home at dusk. Here the jet-ski is in port from dusk to dawn and comes back with its horizon warning.
- **DST, [Pig](https://dontstarve.wiki.gg/wiki/Pig)** — rejected: pigs sleep at night but are still on the map and can be woken. A jet-ski in port is off the map, so night is safe from it without exception.
- **Rejected: a second searchlight boat by day.** It would repeat the launch; the point is a different threat (water, not land) at a different time.

## Risks

- By day the jet-ski sees any launch (it has no searchlight phases, so `LaunchSight` treats every on-duty phase as day sight). The launch already does the same by day, so a day crossing from the coast cay was already seen; nothing changes there.
- `test_patrol_solo` and the spawner tests pin the launch's rolls; the own stream keeps them unchanged.
