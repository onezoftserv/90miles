# Design: el-cocodrilo

## Decisions

- **D1 The same brain as the moray and the boa.** A grab with a `drag_speed_tiles_s` moves whoever is held; without one it pins them as before. The moray, the sea snake and the boa keep their numbers and their tests.
- **D2 The way down the water is worked out once, at the bite**: a flood of the water cells from its spot to the nearest deep one. The jaws lead, the player follows, so nobody is pulled through roots or up a bank.
- **D3 Six seconds at most.** Most inland channels are 10 to 25 tiles from deep water. The spec's roll "in deep water" would there mean a 20 s ride with nothing happening, so the roll also comes when 6 s are up. In a pond that joins no deep water it drags to the farthest reach of the pond.
- **D4 Holding still costs nothing until the roll.** As BESTIARY says, only a mashed second that fails costs 10. Mashing is still the better bet: a drag held to the end costs 20 and bleeding.
- **D5 It spares at 15**, the boa's rule: in place of a cost or a roll that would leave 15 or less it lets go.
- **D6 Where it lies**: water within 1 tile of land and more than 3 from deep water (what the generator calls a channel), 10 tiles clear of the skiff so nobody meets it and El Viejo together. New rule fields: `max_shore_distance_tiles`, `clear_poi_ids`, `clear_poi_tiles`; `zone_feature` CHANNELS is now read. Its rolls come from its own dice, so no other creature moves.
- **D7 Fire keeps it off.** Not in BESTIARY. The hammock, the key's one campsite, touches a channel on some seeds; a camp with a lit fire is the safe place on every other island and stays so here.
- **D8 The held state travels in the capture code** (4), which every peer already gets, joiners included.
- **D9 The lagoon row of `docs/ISLANDS.md`** ("Crocodile 20% on mid chains only") has nothing to apply to: no mid chain has that lagoon.

## Reference games

- **Brogue CE** (`src/brogue/Monsters.c` `monsterCanSubmergeNow`, `MB_SEIZING`; `Globals.c` bog monster): sunk and unseen in its mud, it seizes and holds. Borrowed: hidden in the water, the hold, and that it cannot stay under while it holds. Rejected: a hold that lasts until one of the two dies.
- **DCSS** (`source/dat/mons/crocodile.yaml`): the crocodile's bite drags its victim. Borrowed: the drag as the point of the animal.
- **Shattered Pixel Dungeon** (`actors/mobs/Piranha.java`): it only hunts what it can reach by water. Borrowed: it never leaves its water by itself, and food is a way past.
- **Don't Starve Together** (wiki: Tentacle; Night): something hidden that strikes once from a fixed spot, and light as the safe place at night. Borrowed: both, in our own numbers.

## Measured

Run bot, careful solo, seeds 1 to 20 all sent to the mangrove, with and without the crocodile: the same 12 wins of 20, run for run. The careful bot spends about 90 s on the key, by day, so it never met one. It costs a player who stays the night or walks the banks in the dark; that cost is not measured.
