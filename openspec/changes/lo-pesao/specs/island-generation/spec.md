# Spec Delta

## ADDED Requirements

### Requirement: Heavy finds
After a reef is built, its heavy finds SHALL be rolled by their keeper from the layout alone (its rows and its place in the journey), the same on every peer with nothing sent, without changing the island generator or the island's hash. A reef has heavy finds with the table's chance (0.7), at most the table's count (1), each a row of `heavy_loads.tres` picked by weight, on a free cell of the table's ground (beach, shingle or reef flat) that is reachable on foot from the first landing cell, at least 8 tiles of walking from it, and more than 2 tiles from everything that stands on the island and from its buried cache. Islands of other families and off-graph layouts get none. The same for 1 to 4 players: one offline player finds and moves it alone.

#### Scenario: Solo reefs
- **GIVEN** the 1-player generated reefs for run seeds 1 to 20, with the chance set to 1
- **WHEN** their finds are worked out twice
- **THEN** both times give the same cell and item; each lies on its ground, 8 or more tiles of walking from the landing, clear of the cache; and at least 18 of the 20 reefs have room for one

#### Scenario: Not everywhere
- **GIVEN** the reefs for run seeds 1 to 40 with the shipped chance, and the sandbar
- **WHEN** their finds are worked out
- **THEN** more than 15 and fewer than 40 reefs have one, and the sandbar has none
