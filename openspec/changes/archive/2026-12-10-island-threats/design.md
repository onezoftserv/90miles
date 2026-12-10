# Design: island-threats

## Shape

- `ThreatTuning` (`game/scripts/ai/threat_tuning.gd`, `game/resources/threat_tuning.tres`) is the raid as data: who raids, from which island, the delay, the warning, the wave, the growth, the kick, the two lines and the cue. Its functions are pure (`has_raid`, `warning_for`, `wave_for_one`, `wave`, `grouped_flags`, `growth`).
- `RaidDirector` (`game/scripts/ai/raid_director.gd`) is host only and owned by the island's `CreatureSpawner`, which tells it each day phase and steps it each physics tick. States: IDLE, WAITING (the rolled delay), WARNING (the wave stands at the nest), RAID.
- `NightRaid` (`night_raid.gd`, behavior `NIGHT_RAID`) is one raider: GATHER, MARCH, PINCH, STEAL, HOLD, RETREAT. `Nest` (`nest.gd`, behavior `NEST`) is the nest: QUIET, STIRRING, KICKED, and the count of nights grown.
- `RaidWarning` (`game/scenes/ui/raid_warning.gd`) is one node under each peer's HUD. It reads the creatures' synced state and writes on the notice row.

## Decisions (the owner reviews these after playing)

1. **The warning is the wave itself.** The host spawns the wave at the nest when the warning starts and holds it in GATHER. A creature's `state_id` is already synced, so a client needs nothing new to know a raid is coming: no RPC, no world-state key, no synced property. A late joiner who arrives during a warning sees it too. In the world the crabs are visibly massing at the nest, so the warning is also on the map.
2. **Notice row, not the horizon band.** The band's marks are bearings of things beyond the screen and it has no text; a crab chip would need new HUD art in the kit. The notice row is text every player reads. The warning comes back after any refusal shown over it. The line carries everything; the cue adds nothing a player must hear.
3. **The cue is `compass_rattle`.** No sound in the bank is a crab. The dry rattle is the nearest thing to claws, and it is otherwise heard only by a player holding the broken compass. It is one tuning field (`warning_sound_id`); a sound of its own is a later sound change.
4. **A new creature, not the land crab.** `land_crab` keeps its rule and its tests (6 per beach, 1 food a minute, 5 damage to whoever stays next to it). The raider is `raid_crab`, *cangrejo colorao*: slower (3 tiles/s), 3 damage, a windup, at most 2 bites, steals from the carried inventory too, never enters water. It shares the land crab's frames for now.
5. **Bounded damage.** A raider bites at most `bites_per_raider` (2) times, so a wave of N can take at most N × 2 × 3 health from the party. For one player at stage 4 that is 42; with the nest full grown (13 crabs) it is 78. A lone full-health player is never killed by one raid, but two careless nights without healing kill, which is the pressure asked for.
6. **Per-player waves are dealt, not converged.** Each raider is given a quarry round the party when the wave is counted. It leaves its quarry only for food on the ground or another player within 8 tiles, so a player in the water does not send their crabs across the island to a teammate.
7. **Food draws, an empty bag does not.** A raider crosses the island for a quarry who carries food; a quarry with none is attacked only within 8 tiles (its `sight_radius_tiles`). Dropping food far from camp is a decoy that costs the food; eating it is safe. A starving player with nothing is left alone unless they walk into the wave.
8. **No fire without a bench.** Since inventory-hud a fire site is placed only at a workbench, and the coast cay and the reefs have none (island-generator decision 10). Lifting that is a code and HUD change, not a data edit, so it is not done here. The fire counter is built and tested and works wherever a fire burns; on today's raided islands the choice is the water, the raft, the food and the kick. A raid on an island with a bench and a patrol would make the fire the trade the redesign describes.
9. **Growth is per night, capped at 3, and the kick is daily.** DST's dens grow over many days; an island here is a stop of one to three nights, so growth is fast and small. The kick resets it and is refused while the nest stirs, so it is a day job. A kicked nest still raids that night at the base size: the kick buys smaller raids, not safety.
10. **The nest's place is a pure rule.** The first terrain in `nest_terrain` (scrub, dune, beach) with a free cell that has no water beside it and is walked at least 8 tiles from the landing; of those, the one nearest 14 walked tiles, reading order on a tie. No dice, so a layout always has the same nest.
11. **Seeded rolls.** The delay and the gather spots come from `RaidDirector.raid_stream(run_seed, layout_id)`: sha256 of "<run seed>|<layout id>|raid", as the patrol's stream is built.
12. **Arriving at night.** A party that lands during the night gets that night's raid after the same delay and warning. The warning is the grace.

## Reference games

`reference/` is not cloned in this checkout, so nothing here was read from the three roguelikes' sources. The ideas below are the ones the project's own documents already record: `docs/REFERENCE_DST.md`, `docs/BESTIARY.md` and the la-travesia design. No code, data table or text is copied from any of them.

- **Don't Starve Together** (wiki pages as named in `docs/REFERENCE_DST.md`, in our own words):
  - *Hound/DST* and *Guides/Hound Wave Survival Guide*: a timed attack announced ahead, a warning that shortens and a pack that grows as the run goes on, counts per player with a discount for a tight group. Borrowed whole as the shape of the raid; solo gets the base amount. Rejected: variants of the attacker late in the run, and attackers that swim (the water is our counter).
  - *Spider Den/DST*: a home that holds the attackers, lets them out at night and takes them back at dawn, and grows. Borrowed: one nest per island, out at night, home at dawn. `docs/REFERENCE_DST.md` rejected growth over days and spreading dens because an island is a short stop; this change borrows growth after all, but per night, capped at three and undone by one kick, and still rejects spreading.
  - *Charlie/Darkness*, *Night*: no light at night, a warning, then a penalty that light resets. Borrowed: the fire as a counter, with our twist that it shows to patrols. Rejected: heavy instant hits, as that note already says (too harsh for solo).
  - *Splumonkey/DST*, *Frog/DST*, *Krampus/DST*: thieves that take from the ground, and one that knocks an item out of the carried inventory. Borrowed: the raider takes one carried food with its bite. Rejected: the hidden score that summons a punisher.
  - *Guides/Mob Killing Guide*, *Kite*: a windup before a hit that a step away dodges. Borrowed: the 1 s windup and a raider slower than a walk.
  - *Hound Mound* (leashing): attackers that turn back. Borrowed as the raid's fixed length and the two-bite limit instead of a distance.
- **Shattered Pixel Dungeon**: `docs/BESTIARY.md` records the land crab as "SPD sewer crabs" (a fast, weak early melee creature). Kept for the raider's small numbers. Nothing else was consulted.
- **Brogue CE**: `docs/BESTIARY.md` records the crab's theft as "from Brogue monkeys" (steal one item and run home with it). Borrowed for the raider's steal-and-carry. The la-travesia design records Brogue's "the deeper, the fewer free heals"; the raid leans on it, since bounded damage only presses when healing is scarce.
- **DCSS**: the la-travesia design records that DCSS removed its hunger clock because it only punished slow play. Kept in mind: the nest's growth punishes staying, so it is small, capped and undone by a daily job, not a timer that ends the stay.

## Risks

- A raid on top of the land crabs' thefts may take too much food on a reef at stage 3 and 4. The numbers are one file.
- Raid crabs look like land crabs. A red sheet is an art change.
- The warning uses the notice row, which also shows the selected item's effect line at rest; the warning takes the row for its length.
