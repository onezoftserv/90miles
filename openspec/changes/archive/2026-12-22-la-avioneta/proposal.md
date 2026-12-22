# Proposal: la-avioneta

## Why

`balsero-lore` wrote down a patrol plane (its addition 9: a plane that drops water and food, the American cutter `cutter_us`, its capture `beat_captura_us`) and left it until the coast guard's stealth work shipped. That work shipped, and the plane is the last item on `TASKS.md`'s "Designed, never listed" list. `docs/LORE.md` §7 has the history: rafters stranded on Bahamian cays were found from the air and dropped food and water before being picked up, and §6 says what happened next: since 2017 everybody taken at sea is sent back.

From the middle of the journey on, the Cuban coast guard fades and nothing takes its place. The plane gives the mid and far islands a watcher of their own, one the party may *want* to be seen by.

## What Changes

- **The plane** (`set_pieces/patrol_plane.tres`): on a mid or far island (3 to 5), one stay in five and at most once a run, a patrol plane flies over by day, twice, each time over a player. Its engine is heard about 18 s before it is overhead.
- **Being seen**: a player in the open and not hidden, or a lit fire, that stays half a second within 7 tiles of the point under it is seen. The plane then comes back once more and drops a box of water and food by parachute beside them.
- **The price**: it also calls them in. The next crossing meets the American cutter, whose sweep, chase and ram work as Rodríguez's do.
- **Hiding**: under a roof, crouched in the scrub, in the mangrove or dived, with no fire lit, it sees nobody: no box and no cutter.
- **The American capture** (`beat_captura_us`): Lieutenant Delgado, from Hialeah, gives the party water and food, reads the rule and hands them to Rodríguez, who signs and takes them back to the island before. Nobody takes their matches.
- **New**: two items (a water pouch, an American ration), the white cutter's hull, the lieutenant's portrait, the plane and its box, an engine loop.
- **Weather**: whatever keeps the patrol boats in port or blinds a lookout grounds it.

## Capabilities

### Modified Capabilities

- `island-generation`: the patrol plane over the mid and far islands.
- `crossing`: the American cutter.
- `content-data`: the plane's and the cutter's data.
- `coop-networking`: the plane on every peer.
- `npcs-dialogue`: the American capture.
- `audio`: the plane's engine.

## Impact

- Code: `AvionetaKeeper`, `AvionetaPass`, `AvionetaView`, `AvionetaTuning` (new, `game/scripts/world/`); `CutterTuning` (whose cutter, its scene), `CutterPass`, `CrossingBeat`, `CrossingCutter`, `CrossingCutterLook`; `CaptureScene.play_next`; the island's furnish; the run bot steps and reports it.
- No island's rows, rolls or draws change: the plane has dice of its own.
- The drone (`el-dron`) stays as it is.
