## Context

`RaidDirector` (host only) arms a raid each night: WAITING for a rolled delay, WARNING while the wave stands at the nest, RAID until it is called home. It already stands still while the nest sleeps (`sueno-acumulado`). The spawner's `CreatureWorld.weather()` says what blows over the island, and `PackHunt` reads it against `CreatureData.den_weather_ids` for the dogs.

## Reference games

- **Brogue CE**: borrowed. `monsterAvoids` (`Monsters.c`) keeps every monster out of a cell that would burn, choke or drop it unless it is already in one or is immune: what is deadly for the player to stand in is not free for the monsters. A hurricane is that for a whole island.
- **DCSS**: borrowed, the same idea for weather that moves: `mons_avoids_cloud` (`cloud.cc`), with the exception for a monster that is already in it, who may go on. Here that exception is the way home: a wave that is out walks back and is not taken off the island.
- **Shattered Pixel Dungeon**: rejected. Its levels' feelings and its blobs of gas do not hold back the wandering monsters' clock (`MobSpawner`, `Level.addRespawner`); a wave can come at the worst moment, and there the answer is the stairs. Here nobody leaves the island while the storm blows.
- **Don't Starve Together** (wiki: Beehive): borrowed. Bees go back to the hive at dusk and stay in it all winter: a home that sends out nobody in some weathers is something players read at once.

## Decisions

1. **The wait stands still, and does not start over.** The night's delay is rolled from the run's seed. Holding it keeps the same night for the same run, and a storm that passes at midnight still leaves a raid for the small hours.
2. **A wave at the nest goes in.** It has bitten nobody yet, and whoever read "¡Ahí vienen los cangrejos!" has the storm to look at now. After the storm it waits the shortest delay of the tuning (20 s) and warns again from the start, so nobody meets it with half a warning.
3. **A wave that is out goes home on its feet**, as at dawn: it may carry food, and the player sees them leave.
4. **Data, as the dogs' own**: `den_weather_ids` in `threat_tuning.tres`. A squall does not stop them: it lasts little, it leaves the sea to stand in, and the raft.
5. **No line of its own.** A thing that does not come needs no words, and the row is the storm's.
6. **The land crabs that steal at night are left as they are.** They do no more than pinch and take food, and another change under way has their file.

## Risks

- The storm key is a little kinder on a night with both. It was the one night with no answer to a raid; no number of the storm or of the raid moves.
