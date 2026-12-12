# Proposal: la-sequia

## Why

`agua-dulce` gave the late reefs three ways to make fresh water, and PR #185 (the tiger no longer rams a launching raft) took away the losses that were not about water. Together they left the game too easy for the la-medida targets: on main + agua-dulce the careful bot wins 17 of 20 solo runs and the veteran 14 (targets: careful 35-55%, veteran at most 65%), and the reefs still hold more than a careful player drinks (a lone player's grove keeps 5, 4, 3 and 2 coconuts on islands 3 to 6, its seep 2, 2, 1 and 1 cups), so knowing the still was worth a cup a run. The late stock has to be short enough that water is the late pressure again, and the still, the pot and the catcher are how a player who learned them answers it.

## What Changes

- **The reefs thin from the first one.** Consumables and water on an island thin 20% for each ramp stage from stage 1 (island 3), where they thinned 20% for each stage past stage 1: the ramp starts one reef earlier. A lone player's grove of 5 holds 4, 3, 2 and 1 coconuts on islands 3 to 6 (it was 5, 4, 3, 2) and the seep 2, 1, 1 and 1 cups (it was 2, 2, 1, 1). A steeper 0.3 was measured and rejected (design.md D1).
- **Never under a fifth of the party's share.** The thinning stops at a fifth of what the island holds for the party, so four players on the last reef keep 4 coconuts of a grove of 5, and a steeper ramp could never leave them the single unit the unit floor leaves a lone player; one player's numbers do not change (the unit floor already holds there).
- **A full food share for each extra player.** Consumables are laid ×(1 + 1.0 per extra player), a full share a head, where tuning-pass-2 set 0.8: with the reefs thinning from the first one, four careful players at 0.8 died of hunger in half their runs (D7). Water per head is unchanged (one more seep cup per extra player, one more nailon).
- **The still stays as `agua-dulce` built it.** Measured slower (180 and 210 s a cup) it only cost wins and made knowing it worth less, so its 150 s stay (design.md D4).
- **Coconuts do not spoil.** Measured with a two-day timer they changed nothing: a careful player drinks them within a stop or two (D3).
- **The run bot plays the water as a careful player would.** It reads what a stack's name says (salpreso: never a podrido stack, a pasado one before a fresh one), waits for its still's next cup before a launch when it is short and the cup comes before dark, leaves a still standing when its bag has no room for the cups rather than holding the launch, sets stills in daylight only and not again on an island once one came down for the launch, and keeps them out of reach of every other interact press (a teammate's deposit at the raft site took them down). The table is measured again with the new numbers (D5).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: MODIFIED "The ramp on islands" (20% a stage from stage 1, down to a fifth of the party's share) and "Consumables per extra player" (1.0 a head, it was 0.8).

## Impact

- Data: `party_tuning.tres` (`thin_after_stage` 0, new `thin_floor_share` 0.2, `consumable_per_extra_player` 1.0; `thin_per_stage` stays 0.2).
- Code: `party_tuning.gd` (the new field), `difficulty_scaling.gd` (`thin` stops at the share).
- Test tooling: `tests/helpers/run_bot.gd` (spoilage-aware drinking, the cup wait, the full-bag guard, daylight stills, no second still after the launch take-down, still cells out of reach of presses and reserved while planned).
- Tests: `test_difficulty_scaling.gd` (the ramp, the share, the party multipliers), `test_generated_pickups.gd` (a solo reef's stock by stage, the coast cay for four), `test_la_travesia_net.gd` (the sandbar for two), `test_structure_sync.gd` (a palm's bound for a full party).
- Docs: `GAME_DESIGN.md` (difficulty per head and ramp), `TASKS.md`.
- No new autoload. Solo: the ramp is the same rule for one player, offline; the share floor only matters for a party.
