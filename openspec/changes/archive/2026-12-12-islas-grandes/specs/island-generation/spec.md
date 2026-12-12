# Spec Delta

## ADDED Requirements

### Requirement: Bigger handmade first islands
The handmade sandbar SHALL have 1,650–1,800 land cells (tide pools included) and the coast cay 1,750–1,900 (brackish lagoon included), so island 1 is smaller than island 2 and both are smaller than the first generated reef. The new land SHALL be beach, dune and brush joined to the old land, with brush patches of 8–15 cells for breaking sight, and every land cell SHALL be reachable on foot or wading. One player needs no teammate for any of it.

#### Scenario: A lone player on the bigger sandbar
- **GIVEN** a run with exactly 1 player, offline, standing on the sandbar's solo spawn
- **WHEN** paths over land and shallows are measured from that cell
- **THEN** the sandbar has more than 1,650 land cells, about 1.7 times the 998 it had, and every one of them is reachable

#### Scenario: The order of sizes
- **GIVEN** the built sandbar, the built coast cay and the first reef of a run
- **WHEN** their land cells are counted
- **THEN** the sandbar has fewer than the coast cay, and the coast cay fewer than the reef

#### Scenario: Cover on the new land
- **GIVEN** either built island
- **WHEN** its new land is read
- **THEN** it holds at least four brush patches of 8 to 15 cells each

### Requirement: Handmade islands grow without moving a feature
A handmade layout that grows SHALL add columns only at the end of its rows and rows only at the bottom, so every glyph keeps its cell: no palm, pick-up, sign, spawn, workbench, raft site, decor or point of interest moves, and the item counts stay the same. Only shallows and deep water cells beside the old shore may become land.

#### Scenario: Pinned cells stay put
- **GIVEN** the sandbar and coast cay layouts before and after they grew
- **WHEN** every cell of the old grid is compared
- **THEN** every cell that held land or a feature holds the same glyph, and the pick-up, palm and sign counts are unchanged
