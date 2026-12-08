# Proposal: island-threats

## Why

The design review of 2026-12-07 (la-travesia proposal) found that nothing ashore can kill or even press: a land crab pinches for 5 at night and takes one item a minute, so a careful player is never in danger on land and staying on an island costs only water. La travesía wants the night to be a decision: light and company against being seen. The owner asked on 2026-12-08 for the redesign to keep being built without waiting for answers; the calls made here are listed in design.md for review after playing.

## What Changes

**La cangrejera, the night raid** (creatures-ai)
- From island 2 on, every island has one crab nest (*cangrejera*), dug by a data rule in the scrub away from the landing. Each night, 20 to 60 s after dark, a wave of red land crabs (*cangrejos coloraos*, a new creature, `raid_crab`) comes out of it.
- It is announced: the wave stands at the nest for the warning (24 s, 3 s less per ramp stage, never under 12 s) while every player's notice row reads "¡Ahí vienen los cangrejos!" and a cue plays; then it leaves ("¡Los cangrejos, caballero! Pa'l agua o pa' la candela.").
- The wave is per player: 2 on island 2 (a token), then 4, 5, 6 and 7 by `Journey.stage`; a player standing within 5 tiles of a teammate draws three quarters of a wave; one player draws the base number. Island 1 has no nest and no raid.
- A raid crab walks 3 tiles a second (a player walks 4), bites for 3 after a 1 s windup, takes one food from the player it bit or from the ground and carries it home, and goes home after 2 bites. The wave is called home 90 s after it left, or at dawn.

**Counters, each for one player**
- Water: a raid crab never enters water, and a player standing in the shallows is not bitten.
- The beached raft: no crab comes within 1.25 tiles of it.
- A lit fire: no crab enters its light (5 tiles), as with the land crab; the fire still shows to patrols.
- Food: a crab crosses the island for a player who carries food and ignores one who carries none unless they stand within 8 tiles; food on the ground draws it too. Food eaten cannot be taken.
- Walking away: the crab is slower than a walk and its bite needs a 1 s windup next to its target.

**The nest grows while you stay**
- Every night spent on the island adds 2 crabs to the next wave (3 nights at most).
- By day a player can kick the nest in: a 3 s hold, 15 energy, pays 1 raw crab and 1 more per night it had grown, and sets the growth back to 0. Once a day.

**Data, not code**
- `game/resources/threat_tuning.tres` (`ThreatTuning`) holds every number and both lines; `raid_crab.tres` and `crab_nest.tres` hold the creatures. Two behaviors are appended (`NIGHT_RAID`, `NEST`) and two creature fields (`interact_hold_s`, `interact_prompt_id`).
- The host rolls from a stream seeded with the run seed and the island, runs the raid and syncs the creatures; a client only draws them, and its warning reads their synced state.

## Solo

Everything works, is survivable and is tested with exactly 1 player, offline. One player draws the base wave and no discount is needed. A full-health player who does nothing survives a stage-4 raid hurt (at most 42 damage); one who stands in the shallows or on the raft, or walks away, takes none. Kicking the nest in needs no teammate.

## Capabilities

- Modified: `creatures-ai` (new requirements for the raid, its counters and the nest; "Land crab night theft" is unchanged).

## Impact

- New: `game/scripts/ai/threat_tuning.gd`, `raid_director.gd`, `night_raid.gd`, `nest.gd`; `game/resources/threat_tuning.tres`; `game/resources/creatures/raid_crab.tres`, `crab_nest.tres`; `game/scenes/ui/raid_warning.gd`; `game/assets/art/creatures/crab_nest.png` and its frames; three test files.
- Edited: `CreatureSpawner` (owns the director), `CreatureWorld` (shelter checks), `CreatureNav` (a dry-land grid), `CreatureBrain` and `Creature` (an interaction that follows the synced state, with a hold and a verb from data), `CreatureData` (two behaviors, two fields), and outside the creature slice one line each in `sandbar_island.gd` (the island's index), `run_hud.gd` (the warning node), `hud_text.tres` (the verb "Desbaratar"), `creature_art.tres` and the creatures' `License.txt`.
- No new autoload, no new RPC and no new synced property.
- Not here: a fire without a workbench (island-generator decision 10 stands, so on the coast cay and the reefs the counters are the water, the raft, the food and the kick), a raid sound of its own, a red sprite for the raid crab, hunting crabs, a crab chip on the horizon band.
