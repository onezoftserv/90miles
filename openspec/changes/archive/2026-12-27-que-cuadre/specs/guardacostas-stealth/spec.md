## ADDED Requirements

### Requirement: Back aboard is read as back aboard
When the squad a lure drew is back on its boat, every player who read that the guard had gone ashore SHALL read that they are watching the sea again, also when that boat sends its squad on a sweep in the same instant, except in a squall or in fog, when none of these lines is said ("The guard drawn by your own fire"). That somebody was seen SHALL be read only when the boat's alert has another cause than a sweep. With exactly 1 player, offline, the same.

#### Scenario: Two friends and a sweep that was due
- **GIVEN** two friends who read that the guard went to look at their smoke, and a boat whose sweep is due
- **WHEN** the squad is back aboard and the sweep leaves at once
- **THEN** both read that the guard is back at sea, and neither that somebody was seen

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, in the same case
- **THEN** they read that the guard is back at sea

### Requirement: A party caught in two places
When the American cutter catches what was left of a party while others of it were held, tied up or down on the island, the scene on its deck SHALL say, in a line of Rodríguez's, that the rest are already on his boat and that all go to the same cay. A party caught together on the water hears nothing of it. With exactly 1 player nobody is caught apart.

#### Scenario: Yuni ashore, Papo at sea
- **GIVEN** Yuni rowed off by Rodríguez's squad and Papo alone on the raft
- **WHEN** the cutter rams Papo and the lieutenant's scene plays for both
- **THEN** Rodríguez says where Yuni was, before the scene ends

#### Scenario: Both on the raft
- **THEN** the scene plays as it did
