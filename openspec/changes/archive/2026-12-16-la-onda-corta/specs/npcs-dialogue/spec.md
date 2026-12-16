## MODIFIED Requirements

### Requirement: Found texts
Found texts SHALL be items that open a reading panel; important ones call `DialogueService` with mode `text`. Reading restores +10 morale once. A text heard at a fitting rather than read (the radio fragments on El Loco's radio, island-generation "El Loco's radio") SHALL be no item and open no panel: its entries live in the fitting's data and show on the note label, and a player's first hearing of the fitting in a stay restores the same +10 morale once. Its entries are handwritten, Spanish first in the Cuban voice with formal Spanish for official speech, name generic stations only ("la emisora oficial", "una emisora de Miami"), name no real person and quote nobody real. With exactly 1 player, offline, the lone player reads and hears them alone.

#### Scenario: Reading twice
- GIVEN a player with morale 50 and an unread found text
- WHEN they read it twice
- THEN their morale is 60

#### Scenario: Hearing the radio twice
- **GIVEN** one offline player with morale 50 at El Loco's powered radio
- **WHEN** they hear two broadcasts an hour apart
- **THEN** their morale is 60

#### Scenario: The broadcasts read right
- **GIVEN** the radio cave's broadcasts
- **WHEN** they are checked
- **THEN** each has Spanish and English words and a station, every station is "La emisora oficial" or "Una emisora de Miami", and no broadcast names a real station
