# Proposal: el-ciclon

## Why

The owner's list of missing v1 pieces (2026-12-13) names the storm key with its hurricane night among the island types (`docs/ISLANDS.md` §7, the family variant; `docs/BESTIARY.md` "Weather as a threat"). Today the storm family has no chain, the hurricane is a single line in weather-daynight's "Hurricane boss" with nothing behind it, and island 5 is always the reef. This change builds the storm key as a generated chain with its boss, the hurricane, and offers it at island 5 beside the reef.

## What Changes

- **A new painter, `DuneKeyPainter`** (layout rule `DUNE_KEY`): a long, low key, its spine running north and south: a wide beach on the windward (east) coast, a ridge of dune behind it the length of the island, scrub inland, and a calm lee shore on the west.
- **A new chain, `storm_family`** (family storm, late band), the same island at any index. POIs: the family's house (the signature: a roofed room on the lee side, the family, a little water they share), the casuarina grove (hardwood and dry needles for fire), the wreck field (driftwood, rope and tubes that the hurricane lays again three times over), and the reef's flotsam line. The pages the reef keeps on its empty raft (the caulking recipe, the son's photo, the uncle's watch) lie on the wreck field here, so every path still finds them: the storm key's ground is beach, dune and scrub, and the empty raft needs the reef's rock. Routes: the raft and the raft under sail always; the wreck (Papo's boat) rolled at half.
- **The family.** Rosita, the grandmother of a Cuban family that stayed on the key in 2015, warns the party when they meet her and tells them where to shelter: in her house or dug into the dune. A handwritten talk, Spanish first. No quest.
- **The hurricane** (`weather/huracan.tres`, the chain's boss through a weather boss proxy, `creatures/el_ciclon.tres`): from the landing the sea is too rough to launch; a fixed time after the landing the hurricane comes in and blows for a fixed time, as dark as night, then the trade wind blows and the sea opens. While it blows:
  - the wind pushes every exposed player downwind, 1 tile a second, on land and in the water;
  - an exposed player loses health (a new cause of death, *el ciclón*), enough to kill one who stays out the whole storm;
  - the sea climbs three rings of the island's land over two minutes and goes back down at the end: a fire there goes out, and what lies there is swept away;
  - every fire goes out, the solar still and the rain catcher are torn away, and a raft not tied down is smashed (two pieces of driftwood and a rope are left where it stood, with its locker's stacks); a tied raft loses some integrity.
  - A player is sheltered on a roofed cell (the family's house) or in a pit. While the hurricane is coming or blowing, a pit can be dug on sand or dune with bare hands, slower than with the shovel.
- **Tying the raft down.** A raft job, "Amarrar la balsa" (two ropes, three seconds of work), offered until the hurricane comes in, ties the raft until it sails.
- **After the hurricane** the wreck field is laid again at three times its count, the squall's refills run, and the trade wind fills a sail.
- **Telling.** Each peer's weather window counts the hurricane down; the local player says a line when it is warned, when it comes in and when it passes; a boss bar shows the time it has left; a refused launch says the sea is too rough.
- **The fork.** Island 5 (`journey.tres` stop 5) holds `reef_traps` and `storm_family`, equal weights, both offered; the party picks at the arrow post on island 4. The tiger stays the reef's boss.
- **The run bot** ties the raft down when it has or can find the rope (the careful bot), shelters in time (the house, or a pit by hand in the dune when the house is too far for the time left), and waits the storm out; the novice runs for the house when it comes in.
- **Art**: the family's house, the casuarina grove and the wreck field (own work); the dune and the pit have art already.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `weather-daynight`: MODIFIED "Weather states" (the hurricane is told from the landing, not a day ahead) and "Hurricane boss" (as built: its timeline, wind, harm, surge, destruction, shelter and aftermath).
- `island-generation`: ADDED "The dune key painter" and "Storm key contents".
- `player-movement`: ADDED "The hurricane's wind".
- `survival-meters`: ADDED "The hurricane's harm".
- `crafting-inventory`: ADDED "Digging in by hand".
- `escape-routes`: ADDED "The sea closed by the hurricane" and "Tying the raft down".
- `npcs-dialogue`: ADDED "La familia de Bahamas".
- `journey`: ADDED "The storm key at island 5".
- `ui-shell`: ADDED "Telling the hurricane".
- `art-pass`: ADDED "Storm key art".

## Impact

- Data: `chains/storm_family.tres`; POIs `casa_de_la_familia`, `casuarinas`, `campo_de_restos` (and the reef's `flotsam_line`); `found_pages.tres` rows on `campo_de_restos`; `weather/huracan.tres`; `creatures/el_ciclon.tres`; `npcs/rosita.tres` with her look and talk; a hand-dug pit recipe; `journey.tres` stop 5; `death_one_liners.tres` (the hurricane); `hurricane_tuning.tres` (times, harm, damage, lines and hints); art for the house, the grove and the wreck field.
- Code: `DuneKeyPainter` (new), `IslandGenerator.PAINTERS`; `HurricaneKeeper` (new: the timeline on the host, synced to every peer and joiners); the wind in `PlayerBody` and `MovementModel` (host and the owner's prediction); the harm (host); the surge as a `TideKeeper` mode that rises and falls; the destruction (fires, still, catcher, loose pick-ups, the raft); `StormShelter` (roof or pit); the hand-dug pit; `Raft` tied state; `IslandRoutes` refusal while the sea is closed; the HURRICANE refill in `SandbarIsland`; HUD pieces; the run bot.
- Tests: `test_el_ciclon.gd` (generation over seeds, pure rules), `test_el_ciclon_solo.gd` (1 player, offline, through the shell: the warning, a dug pit, the push, the harm, the surge, the smashed and the tied raft, the aftermath, the house), `test_el_ciclon_net.gd` (host and client: the same storm, a client's push predicted, the harm on the host, a joiner mid-storm); the island 5 tests that read its pool.
- Docs: `docs/ISLANDS.md` §7 "Built as", `docs/BESTIARY.md` hurricane row, `docs/GAME_DESIGN.md` §5 hurricane row, `TASKS.md`.
- No new autoload. Solo: a lone player is warned, digs a pit or walks to the house, ties the raft and waits the storm out alone; nothing needs a teammate.
