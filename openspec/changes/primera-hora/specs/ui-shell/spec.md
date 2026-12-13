## MODIFIED Requirements

### Requirement: Objective while building the raft
While the raft is not built, the objective row SHALL read the level's raft site and the local player's synced inventory. On a site with build stages it reads only what the stage being worked still needs (with every earlier stage's), the same items the site's prompt names; on a site without stages, the whole recipe. For the first such input, in recipe order, whose count in the site plus the inventory is below the need: "Arma la balsa: N/M <noun>" (N that sum, M the need, the noun the item's short name). Once all are covered: "Lleva to' pa' la balsa" until the site holds them, then "Dale a la balsa: P%", the build's progress. Solo, the counts are the player's own.

#### Scenario: The first stage first
- **GIVEN** a solo player, offline, on the sandbar with an empty raft site, carrying nothing
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Arma la balsa: 0/2 cámaras", the tubes the first stage lashes

#### Scenario: Counting what is carried and what is in
- **GIVEN** a solo player, offline, carrying 4 driftwood, with 2 driftwood, 0 inner tubes and 0 rope in the raft site
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Arma la balsa: 0/2 cámaras"

#### Scenario: The next stage
- **GIVEN** a solo player, offline, carrying 6 driftwood, whose raft site holds 2 tubes and 1 rope and is worked to the end of its first stage
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Arma la balsa: 1/2 sogas"

#### Scenario: Everything in hand
- **GIVEN** a solo player, offline, carrying 6 driftwood, 2 inner tubes and 3 rope, with an empty raft site
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Lleva to' pa' la balsa"

#### Scenario: Building
- **GIVEN** a solo player, offline, whose raft site holds every input and is 40% built
- **WHEN** the HUD is drawn
- **THEN** the objective row reads "Dale a la balsa: 40%"

#### Scenario: A client's row follows the host's site
- **GIVEN** a host and a client on the sandbar, the client carrying nothing
- **WHEN** the host deposits 6 driftwood in the raft site
- **THEN** the client's objective row reads "Arma la balsa: 0/2 cámaras"
