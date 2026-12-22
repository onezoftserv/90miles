# island-generation delta: cada-uno-en-su-lao

## MODIFIED Requirements

### Requirement: Places with an aura
An on-graph island SHALL stand at most one set piece that names an Ánimo aura. The piece is picked on every peer from the layout alone (its rows and the island's number in the run): by weight among the island set pieces whose `min_island` is at most the island's number, after which the piece's own `chance` decides whether it stands. It stands on a free sand cell that is at least `place_min_walk_tiles` of walking from the first landing cell and `place_clear_tiles` clear of everything else standing on the island and of its buried caches. A piece that names a standing POI (the wrecked raft: `balsa_vacia`) is that POI on an island that has it under its own look: its aura and its rite are there, nothing more is drawn, and it reads the POI's description. Nothing is sent for it. The piece is a flavour sign: looking at it opens its text on the reader's HUD and changes nothing. The sandbar (island 1) and an off-graph layout get none. A one-player island gets the same piece on the same cell.

#### Scenario: Every peer stands the same place
- **GIVEN** the coast cay as island 2 worked out twice
- **WHEN** each working-out furnishes the island
- **THEN** both stand the same set piece on the same sand cell, and no message was sent

#### Scenario: Not every island has one
- **GIVEN** 200 different seeds for island 3
- **WHEN** the piece is picked for each
- **THEN** some islands get the Virgencita, some the wrecked raft and some nothing

#### Scenario: The sandbar and the secret cay have none
- **GIVEN** one offline player on the sandbar, and later on the secret cay
- **WHEN** each island is furnished
- **THEN** neither has a set piece with an aura

#### Scenario: One raft with nobody
- **GIVEN** one offline player on a reef that draws the wrecked raft
- **WHEN** the island is furnished
- **THEN** its rite is held at the empty raft and no other raft lies on the sand; where the empty raft is marked as rescued, the wreck stands on its own sand
