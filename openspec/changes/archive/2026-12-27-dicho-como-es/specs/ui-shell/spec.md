## ADDED Requirements

### Requirement: The hurricane from under a roof
When the island's hurricane starts, a player who is already where it does no harm (under a roof, or down in a dry pit or back room that the surge will not take: "Under cover where the sea stays out") SHALL say so in their own voice, and SHALL NOT be told to get inside or into a pit. Whoever is in the open is told as before. Each player's own place decides their own line; the same with exactly 1 player, offline.

#### Scenario: Solo, waiting in the family's house
- **GIVEN** one offline player under the family's roof while the hurricane is warned
- **WHEN** it starts
- **THEN** they say that this time they are under cover, and nothing sends them inside

#### Scenario: Solo, still on the beach
- **GIVEN** one offline player on the open sand while the hurricane is warned
- **WHEN** it starts
- **THEN** they say to get inside or into a pit

### Requirement: A stranger's raft is not yours
The word beside Ánimo that names a place SHALL NOT read as something about the player's own raft, whose window stands right under it: the wrecked raft of others is named by what lies there ("chaleco vacío" / "empty life vest"). A newcomer's own line as they land SHALL be true with their party beside them or far away. The same with exactly 1 player, offline.

#### Scenario: Solo, by a wrecked raft
- **GIVEN** one offline player with a sound raft of their own
- **WHEN** they stand by the wrecked raft of others
- **THEN** the word beside Ánimo speaks of the empty vest and of no raft

### Requirement: No sleeping tip with a hurricane on its way
While the island's hurricane is warned or blowing, the tip that says how the night goes by ("Fogatica y [R] al lado: descansas y la noche vuela", and its line for a party) SHALL NOT be shown: the goal says to tie the raft down and to find a roof, and a small fire gives neither. Without a hurricane the tip comes as before. The same with exactly 1 player, offline.

#### Scenario: Solo, night on the storm key
- **GIVEN** one offline player awake at night with nowhere to sleep, the hurricane two minutes away
- **WHEN** the moment of the tip comes
- **THEN** no tip is shown, and the goal goes on saying what to do before the wind comes
