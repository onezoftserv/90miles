## ADDED Requirements

### Requirement: The run bot fishes and roasts
The run bot's careful policy and its rusher SHALL, by default (`RunBot.fish` -1), fish and roast; `--fish=0` on `run_bot_table` turns both off for every policy and `--fish=1` turns them on for every policy. With exactly 1 player, offline, the same holds.

- **Fishing for a need:** with hunger under its eat threshold, nothing carried or known on the island that feeds it, a line or a spear in its bags (`LINE_FISH`, `SPEAR_FISH`) and room in them for a fish, the bot walks to the nearest cell it can fish from (for the line, dry ground with deep water within the food tuning's `line_reach_tiles`; for the spear, one of `spear_terrain`, and only with the energy a strike wants), clear of any creature that stings or pinches, holds the work for the hand's own time (`HandWork.hold_time_for`) and has the hand do it (`HandWork.work`). The need ends at the first fish.
- **Fishing for spares (careful only):** with a raft, no norte heard (`WorldSky.norte` 0), fewer spare food items than it carries for a crossing, a launch held by a squall felt coming, warned or falling, and standing within 4 tiles of its raft (`RunBot.SPARES_NEAR_RAFT_TILES`), the careful bot fishes from a cell as close to the raft until it has its spares or the squall's wait ends. It does not fish for spares while a lookout holds the launch (that wait ends in seconds), nor away from the raft.
- **Limits:** thirst with a drink in reach ends any fishing; a raid, a patrol's light or a hunting soldier end it as they end every task; an island gives 150 s of fishing at most and none after 60 s without a fish.
- **The tool (careful only):** the careful bot without one picks up a line or a spear lying where it knows, else makes a spear at the island's workbench with its blade and one driftwood beyond what the raft wants; never once the norte has been heard.
- **Roasting:** before eating raw food that roasts (`cooks_into`), the bot puts it on the sticks of a burning fire within 20 tiles (an empty pot on the fire comes off first), waits out the roast, takes it off and eats it roasted. The careful bot lights a fogatica just for it only for a need (hunger under its eat threshold or energy under its own), when the island has two driftwood beyond what the raft wants (carried or lying where it knows), tinder at hand and no patrol's light near; spares are roasted only on a fire already burning, and a top-up never eats raw food a fire could roast later. A player who roasts eats raw food after any other food.
- **Counted:** each run's report has `food` (spears made, fish on the line and with the spear, seconds fished, pieces roasted, fires lit to roast, pieces eaten raw and roasted), printed on a `RUNBOT food` line.

#### Scenario: A hungry bot with a line
- **GIVEN** a careful solo bot on the sandbar with a fishing line, hunger 30, nothing on the island to eat, and the hand's dice pinned to a bite
- **WHEN** it is driven
- **THEN** it walks to dry ground with deep water within the line's reach, brings up one fish, ends the task and eats the fish

#### Scenario: A raw fish and a burning fire
- **GIVEN** a careful solo bot, hungry, with one raw fish and a lit fire near
- **WHEN** it is driven
- **THEN** the fish goes on the sticks, comes off roasted after its cook time and is eaten roasted; nothing is eaten raw

#### Scenario: Fishing off
- **GIVEN** the same bot with `fish` 0
- **WHEN** it is driven
- **THEN** it eats the raw fish raw and the sticks stay bare

#### Scenario: Spares are fished only by the raft
- **GIVEN** a careful solo bot, fed but short of spare food, with a fishing line and a built raft 16 tiles away
- **WHEN** it looks for somewhere to fish for spares
- **THEN** it does not go fishing; standing on the raft, it counts as by the raft
