# Spec Delta

## ADDED Requirements

### Requirement: Luto
When a player dies, the host SHALL apply the ally's-death morale change to every player still alive and each of them SHALL carry that death, marked with the number of the island the party was on (the island left, for a death during a crossing). A player's morale ceiling is 100 less 15 for each death carried, and never less than 55; morale SHALL never rise above the ceiling, and lowering the ceiling takes morale down to it at once. The ceiling reaches every peer. A dead player carries nothing. The game never shows how many deaths a player carries. Luto needs a teammate: with exactly 1 player nobody else can die, so a solo player never carries it (see "The rite" for what solo has instead).

#### Scenario: A teammate dies
- **GIVEN** three players on island 2, one of them with morale 60
- **WHEN** one of the others dies
- **THEN** each survivor's ceiling is 85, the one with 60 has 30, and the dead player's ceiling is still 100

#### Scenario: The ceiling holds
- **GIVEN** a player whose ceiling is 85 with morale 85
- **WHEN** they gain 50 morale, then lose 40
- **THEN** morale is 85, then 45

#### Scenario: A second death weighs more, to a limit
- **GIVEN** a player carrying one death
- **WHEN** a second teammate dies
- **THEN** their ceiling is 70; carrying any number, it is never under 55

#### Scenario: A solo player carries nothing
- **GIVEN** one offline player on island 3
- **WHEN** they play the island through
- **THEN** their ceiling is 100 throughout and nothing was sent

### Requirement: The rite
From island 2 on, an on-graph island with a sand cell beside water SHALL have a rite point on its shore, on the same cell on every peer, and a memorial set piece SHALL have one beside it. A living player who carries a death from an earlier island may hold interact at either for 3 s; so may anyone at a memorial that has not been tended. If the holder carries 2 driftwood and no cross stands at that point, the rite plants a cross (the wood is taken, and the cross stands there carrying the rite's aura); otherwise it casts a flower to the sea and takes nothing. The host then lifts every death from an earlier island off the holder and off each living teammate within 5 tiles of the point, gives +10 morale to each player it lifted something from (and to the holder of a memorial's first rite), and each of those players' libretas gains one line. A memorial that has been tended carries the rite's aura instead of its own. Deaths from the island the party is on are not lifted. Solo alternative: a solo player carries no luto, so the shore's point offers them nothing; the rite at a memorial is theirs as an optional comfort, with the same +10, the same change to the place and a line in la libreta.

#### Scenario: A cross on the next island
- **GIVEN** a survivor who carries a death from island 2, on island 3 with 3 driftwood and morale 50
- **WHEN** they hold interact at the shore's rite point for 3 s
- **THEN** their ceiling is 100, their morale is 60, they have 1 driftwood, a cross stands by the water and their libreta has one more line

#### Scenario: A flower when there is no wood
- **GIVEN** the same survivor with 1 driftwood
- **WHEN** they hold the rite
- **THEN** the weight is lifted, they still have 1 driftwood and no cross stands

#### Scenario: Too soon
- **GIVEN** a survivor on the island where their teammate died
- **WHEN** they stand at the shore's rite point
- **THEN** no rite is offered; on the next island it is

#### Scenario: Standing in it
- **GIVEN** two survivors 4 tiles apart at the shore's point and a third 7 tiles away, all carrying a death from an earlier island
- **WHEN** one holds the rite
- **THEN** the two have nothing left to carry, and the third still does and can still hold it

#### Scenario: Only the host decides
- **GIVEN** a client whose player carries a death from an earlier island
- **WHEN** the client's own copy of the rite point reports a use
- **THEN** nothing changes on the host; when the host completes that player's hold, the client's ceiling is 100 and the cross stands on both

#### Scenario: A solo player tends a wreck
- **GIVEN** one offline player with morale 40 beside a wrecked raft's rite point
- **WHEN** they hold interact for 3 s
- **THEN** morale is 50, the wreck no longer sinks morale, la libreta has one more line, and a second hold is not offered
