# Spec Delta

## ADDED Requirements

### Requirement: Bull shark in the river
A bull shark (`tiburon_toro`, `docs/BESTIARY.md` #16) SHALL patrol deep, shallow and brackish water within 14 tiles of where it was posted, with no shore margin, so it comes right up to the bank. It investigates a swimmer within 8 tiles, circles them for 4–7 s with its fin rising through the last second, then strikes only a swimmer who qualifies under "Shark targeting" (bleeding, below 20 energy, or alone: no other player and no living companion within 5 tiles): 30 damage and bleeding, a 4 s retreat, then it circles again. A swimmer who does not qualify is circled and left alone for 20 s. A swimmer who climbs onto land is out of reach and given up with its tell. Any noise that reaches it (the noise's position within the noise's radius of the shark) sends it away from everyone for 20 s, and it strikes no one meanwhile. A spear hit in its tell sends it off for 15 s as the reef shark's nose does. It has 70 health and swims at 4 tiles a second. The reef shark keeps its own rules: it never strikes on ALONE, a noise does not send it off, and its patrol is not tied to its post. Only the host runs it; one offline player is the host.

#### Scenario: Solo, alone in the river
- **GIVEN** exactly one offline player swimming clean at energy 80 in a river's brackish water, with no companion, and a bull shark 4 tiles away
- **WHEN** its circle ends
- **THEN** the player is struck once for 30 damage and bleeds, and the shark retreats

#### Scenario: Solo, a companion swims beside them
- **GIVEN** the same player with a living companion 3 tiles from them
- **WHEN** the bull shark's circle ends
- **THEN** the player is not struck, and the shark leaves them alone for 20 s

#### Scenario: Two players swim together
- **GIVEN** a host and a client swimming clean 2 tiles apart in the river
- **WHEN** a bull shark circles one of them to the end
- **THEN** neither is struck

#### Scenario: Solo, the conch horn sends it off
- **GIVEN** exactly one offline player swimming alone while a bull shark circles them
- **WHEN** the player blows the conch horn (a noise of 15 tiles)
- **THEN** the shark leaves at once, strikes nobody for 20 s, and then patrols again

#### Scenario: Out on the bank
- **GIVEN** a bull shark circling a lone swimmer one tile from the river's bank
- **WHEN** the swimmer climbs onto the bank before the circle ends
- **THEN** they are not struck and the shark gives them up with its tell

#### Scenario: It keeps to its river
- **GIVEN** a bull shark posted in a river with nobody in the water
- **WHEN** 120 s pass
- **THEN** every cell it occupied was water within 14 tiles of its post

#### Scenario: The reef shark is unchanged
- **GIVEN** a reef shark and a clean swimmer alone at energy 80 in deep water
- **WHEN** its circle ends, and when a noise of 15 tiles is made beside it
- **THEN** it strikes nobody and the noise does not send it off

## MODIFIED Requirements

### Requirement: Creature navigation
Each island SHALL build two `AStarGrid2D`s from its terrain: a land grid (beach 1, dune 1.5, mangrove 3, shallows 2, deep water solid) and a water grid (deep, shallow and brackish water only, cells closer to land than the creature's shore margin solid). A creature moves only on the grid of its domain, air creatures ignore terrain, and each creature recomputes its path at most every 0.5 s. The same holds with exactly 1 player.

#### Scenario: Shark stays in the water
- GIVEN a 1-player sandbar whose player stands on the beach and a reef shark that saw them swim
- WHEN 60 s pass
- THEN every cell the shark occupied was deep or shallow water at least 2 tiles from land

#### Scenario: A river is water
- **GIVEN** an island with a river of brackish water joined to the sea
- **WHEN** a creature with no shore margin paths from the sea up the river
- **THEN** its path runs on the river's brackish cells and never on land
