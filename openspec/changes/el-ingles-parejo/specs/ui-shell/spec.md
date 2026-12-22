## ADDED Requirements

### Requirement: Un solo inglés
The game's English SHALL read as one hand wrote it: US spelling, a "cay" for an island of the run (the Florida Keys and Key West keep their names, and a key opens a door or sits on a keyboard), "fresh water" for agua dulce, people who stand in line, straight quotes, and one name for each thing. Slang that carries the game (*guagua*, *resolver*, *libreta*, *asere*) SHALL stay in Spanish. Every Spanish text of the data SHALL have its English. What a player reads around a run (Recuerdos with its logbook, the oficio window, the credits) SHALL be in the chosen language and stay inside the 640×360 view in both. A line said on the crossing SHALL fit the two rows it is drawn on, in both languages. It is the same for one player offline and for a party, each reading their own language.

#### Scenario: One English across the data
- **WHEN** every English text of the resources and the menu catalog is read
- **THEN** none has a British spelling, a "key" or "cayo" that means an island, a "queue", "sweet water" or a curly quote

#### Scenario: Nothing left without English
- **WHEN** the resources are read
- **THEN** every Spanish text a screen can show has an English one beside it

#### Scenario: A solo player reads the log in English
- **GIVEN** one offline player with English chosen and five runs behind them
- **WHEN** they open Recuerdos
- **THEN** the level's line, what was carried over, what was taught and the logbook read in English

#### Scenario: The oficio window holds its longest text
- **GIVEN** the window at the start of a run, in Spanish or in English
- **WHEN** any oficio is chosen
- **THEN** the whole window is on the view

#### Scenario: The cutter's warning is read whole
- **WHEN** the crossing says a warning, a set encounter's line, or how sargassum and a waterspout are dodged, in either language
- **THEN** it takes two rows at most
