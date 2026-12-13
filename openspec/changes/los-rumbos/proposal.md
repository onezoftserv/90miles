# Proposal: los-rumbos

## Why

A run is a line today. `journey.tres` lists sandbar, coast cay and four `reef_traps` cays, and every run sails the same six stops. `endings-progression` "Run structure" asks for more: "3–5 from the mid/far chains with branching ... The run seed determines the branch graph; players choose at branch points when two routes lead to different chains." The owner's list of missing v1 pieces (2026-12-13) names the island types still unbuilt (mangrove, rocky key, lighthouse, storm key, shipwreck reef, the final approach) and "branching paths between islands". The new island types need a place in the run, and that place is a fork. This change builds the frame they hang on: forks dealt by the run seed and the party's choice of heading. The changes after it add the chains and the forks that offer them, the lighthouse's first (`el-faro`).

## What Changes

- **A journey stop can be a pool.** `JourneyData.stops` gives each stop the islands it may hold (`JourneyStopData`: options, weights, how many a run is offered). The run seed deals each stop's offers from a SHA-256 stream of its own, so every peer deals the same with nothing sent and the deal moves no island's generation. A stop offered more than one island is a fork. Run seed 0 (tests, dev scenes) is the island as drawn: the main line first. With no stops (the shipped journey in this change) the journey is the line it was.
- **The party has one heading at each fork.** It is the host's, every peer keeps it, and every crossing that leaves goes there, whatever its route: a session runs one live island. Unchosen, it is the first offer.
- **The arrow post.** On an island with a fork ahead, a driftwood arrow nailed to a post stands 3 cells from the raft site, at the same cell on every peer. Any player holds interact at it (0.6 s) to turn the heading to the fork's next offer; its prompt names the heading now ("[E] Cambiar rumbo (ahora: El cayo del faro)"). Once a crossing has left the island the heading holds and the post cannot be turned.
- **The words.** Three seconds after landing on an island with a fork ahead, the notice row names the offers and where the arrow is. A turn is told to everyone ("Rumbo: …" to the player who turned it), and when a crossing leaves, whoever stays ashore reads where it went.
- **Co-op.** A client's hold reaches the host as any interaction does; the host turns the heading and tells every peer (one reliable RPC). A joiner hears the headings and whether this island's holds in the world state. Captures follow the heading: a release lands the party where it was heading, a restart replays the island before.
- **Reef shapes stay apart.** `IslandShapes` deals a card to every stop whose pool holds the chain, whichever way the party went, so the deal needs no heading.
- **Nobody stands on the post.** NPCs never take the post's cell.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `journey`: MODIFIED "The journey's data" (stops as pools, the offers), "Travel follows the journey" (a fork leads to the party's heading); ADDED "The heading at a fork", "The arrow post".
- `endings-progression`: MODIFIED "Run structure" (the run seed deals the forks, the party's heading picks the path, every path 6 islands).

## Impact

- Data: `JourneyStopData` (new Resource), `JourneyData.stops` (empty in the shipped journey: no fork until `el-faro`), `hud_text.tres` (the prompt and five lines), the arrow post's art (`rumbo_post.png`, `rumbo_post_frames.tres`, hand source and recipe entry).
- Code: `Journey` (`stop`, `pool`, `holds`, `offers`, `is_fork`, `island_name`), `IslandTravel` (headings, `turn_heading`, the heading RPC, the hold, the world state), `RumboKeeper` and `RumboPost` (new), `RumboWords` (new HUD watch), `SandbarIsland` (a crossing that leaves holds the heading), `IslandShapes`, `NpcKeeper`, `CoopSession` (two world-state keys), `GameShell` and `RunHud` (wiring).
- Tests: `test_los_rumbos.gd` (the deal), `test_los_rumbos_solo.gd` (1 player, offline, through the shell on a fixture fork), `test_los_rumbos_net.gd` (a client turns the heading, a joiner hears it).
- Docs: `docs/GAME_DESIGN.md` §2 and §3, `docs/ISLANDS.md` (run structure), `TASKS.md`.
- No new autoload. Solo: the lone player turns the post and every rule is the same; a 1-player test sails a fork offline.
