# Spec Delta

## ADDED Requirements

### Requirement: Reef tinder
Island `reef_traps` SHALL lay 2 dry grass as ambient pick-ups on scrub cells at least 12 tiles apart, one unit each, never respawning and the same for 1 to 4 players, after every other pick-up so that none of them moves. With the reef's 8 driftwood this lets a fire be made on a reef, which has no workbench: `island-generator` decision 10 chose "no workbench on the reef" so that a fire without a bench would be its own crafting change, and `fire-anywhere` is that change. The reef still has no workbench, no rain catcher and no lighter. One offline player reaches both pick-ups from the first landing cell over land.

#### Scenario: Solo reef tinder
- **GIVEN** 1-player generated reefs for run seeds 1 to 20
- **WHEN** their pick-ups are counted
- **THEN** each holds exactly 2 dry grass, both on scrub, and 8 driftwood
