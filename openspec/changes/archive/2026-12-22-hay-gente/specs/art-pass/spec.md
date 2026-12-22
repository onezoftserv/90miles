# Spec delta: art-pass

## ADDED Requirements

### Requirement: Somebody's home
A house where people live SHALL show lit windows while the sky is dark: the lighthouse keeper's, the storm key's family's and the fishing village's. Only the glass of the windows is lit, as the house's picture shows it at that moment, with a small warm pool on the wall and the ground before it, as strong as the sky is dark, and the night this peer sees opens round it. A building nobody lives in (the dark lighthouse's house, the resort's shell) SHALL show none. It is drawing only: a lit window is no light for any rule, so it neither shows a player to a patrol, nor holds a creature back, nor counts as company. Solo, offline, it is the same.

#### Scenario: Night at Caridad's
- **GIVEN** one offline player on the lighthouse key
- **WHEN** night falls, and then day comes
- **THEN** the windows of her house are lit, then dark, and the number of lights the rules know is the same throughout

#### Scenario: The raft in the living room
- **GIVEN** the village house whose picture has a raft before one of its windows
- **WHEN** it is night
- **THEN** the glass that shows is lit and the raft before it is not

### Requirement: The lighthouse's lamp
The lighthouse's tower SHALL be drawn tended on the standard lighthouse and abandoned on the dark one: panes out, paint gone, creeper up its side, its door ajar, on the same foot. While the run's flags light the last crossing's beam, by Caridad's hand or by a player's fuel, the tower's glass SHALL burn by day and night, and at night two beams back to back SHALL turn over the island, drawn over the night's dark and under the HUD, with the night opened round the lantern. Every peer reads the flags and turns the beams by its own clock; nothing is sent. Drawing only: no rule sees the beams. Solo, offline, it is the same.

#### Scenario: Caridad lights it
- **GIVEN** one offline player on the standard lighthouse at night, the tower dark
- **WHEN** Caridad lights the lamp
- **THEN** the glass burns and the two beams turn, and at noon the glass still burns with no beam

#### Scenario: The lamp nobody keeps
- **GIVEN** one offline player on the dark lighthouse at night, the tower abandoned, the house shut and no window lit
- **WHEN** the player pours in the fuel
- **THEN** the same tower's glass burns and its beams turn, and the house stays dark

## MODIFIED Requirements

### Requirement: A shelter drawn per chain variant
The building drawn over an island's roofed shelter cells SHALL be chosen first by the island's chain and variant together, then, if none is named for them, by the island's layout and its chain as before. A variant with no building of its own is drawn as its chain's standard island. A standard island draws exactly what it drew before. Drawing only: nothing in the simulation reads it. With exactly 1 player nothing differs.

#### Scenario: The hotel's island draws the hotel
- **GIVEN** a storm key that drew the hotel, and one that drew the standard
- **WHEN** each is drawn
- **THEN** the first draws the hotel's shell over its roofed cells, and the second draws the family's house

#### Scenario: The dark lighthouse draws its house shut
- **GIVEN** a lighthouse key that drew the dark lighthouse, and one that drew the standard
- **WHEN** each is drawn
- **THEN** the first draws the keeper's house shut up over its roofed cells, and the second draws it lived in

#### Scenario: A variant with no building keeps its chain's
- **GIVEN** a lighthouse key whose variant names no building
- **WHEN** it is drawn
- **THEN** the keeper's house is drawn over its roofed cells, as on the standard lighthouse
