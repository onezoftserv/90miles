# Spec Delta

## ADDED Requirements

### Requirement: The village's art
The fishing village's standing pieces SHALL be drawn by own-work art in the master palette, rimmed by the structure builder like every structure sheet: the fishermen's house (48×48: a plank house with faded sea-green walls, a patched zinc roof, an open dark doorway and a net hung on its side, drawn standing on its roofed 3×3 like the family's house, one over each of the village's three roofs; the island's shelter art for the coast cay's `caserio`, whose roofs take the hut shade) and the rusted well (24×24: the lighthouse well's stone ring with a rust-red frame, a broken crank and murky water, an upright decor). The dock on the bay is drawn with the lighthouse dock's look. The grapefruit, the grapefruit steak and the bicycle tube get their own icons (16×16). Their sources are hand-drawn files in the art fixes folder with licence blocks in both licence files; the art checks and the art unit tests pass. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: The village stands drawn
- **GIVEN** island 2 drawing the village, for a 1-player run
- **WHEN** it is drawn
- **THEN** a fishermen's house is drawn over each of its three roofs, the rusted well and the dock at their cells, and no watch post, each in master palette colours

#### Scenario: The bunker keeps its post
- **GIVEN** island 2 drawing the standard coast cay
- **WHEN** it is drawn
- **THEN** the watch post is drawn over its block and no fishermen's house stands
