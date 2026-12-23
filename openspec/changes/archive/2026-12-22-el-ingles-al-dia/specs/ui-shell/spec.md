## MODIFIED Requirements

### Requirement: Un solo inglés
The game's English SHALL read as one hand wrote it: US spelling, a "cay" for an island of the run (the Florida Keys and Key West keep their names, and a key opens a door or sits on a keyboard), "fresh water" for agua dulce, people who stand in line, straight quotes, and one name for each thing: what a text calls an item, a creature, a vessel or a place SHALL be the name the game shows for it (the patrol boat, the Fuel drum, a sandbar and never a bar, a run for a whole game and a crossing for one leg of sea). Slang that carries the game (*guagua*, *resolver*, *libreta*, *asere*, *bodega*, *almendrón*) SHALL stay in Spanish; a Spanish word that is not slang and that no text explains SHALL be translated. A joke of the Spanish SHALL land in the English, in words an English reader laughs at, not word for word. A prompt SHALL read as one sentence, so a name that starts with an article is written into it. Every Spanish text of the data SHALL have its English. What a player reads around a run (Recuerdos with its logbook, the oficio window, the credits) SHALL be in the chosen language and stay inside the 640×360 view in both. A line said on the crossing SHALL fit the two rows it is drawn on, in both languages. It is the same for one player offline and for a party, each reading their own language.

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

#### Scenario: One name for each thing
- **WHEN** every English text of the resources and the menu catalog is read
- **THEN** none says "nailon", "jejenes", "candela", "apagón", "carné" or another word no player was taught, "fuel jug" for the Fuel drum, "the guard's boat" for the patrol boat, "the last bar" for the last sandbar, or "the trip" for the run in a menu

#### Scenario: Solo, talking to someone named with an article
- **GIVEN** one offline player beside the tourist
- **WHEN** the prompt to talk shows
- **THEN** it reads "Hablar con el turista" or "Talk to the tourist", with no capital in the middle

### Requirement: Telling the twin bars
On a run whose island 1 drew the twin bars, this peer's own player SHALL say "Dos bancos y un canal por el medio... Aquí alguien se va a mojar." ("Two sandbars and a channel down the middle... Somebody's getting wet here.") once, as any variant's line is told, and the map page names the island "Los bancos gemelos" ("The twin sandbars") with the twin bars' description. A run that starts on the crescent says no variant line. The sign on the ford's north bank reads "Por aquí se cruza seco cuando la marea 'tá baja. Si 'tá alta, arrastra los pies, que el canal 'tá lleno de rayas." ("You cross here dry when the tide's out. When it's in, shuffle your feet: the channel's full of stingrays."). With exactly 1 player, offline, the lone player says the line and reads the sign.

#### Scenario: Solo starts on the twin bars
- **GIVEN** a 1-player run, offline, whose island 1 `sandbar` drew the variant `gemelos`
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says the twin bars' line once, and the map page names the island "Los bancos gemelos"

#### Scenario: The crescent says nothing new
- **GIVEN** a 1-player run, offline, starting on the standard sandbar
- **WHEN** the island has loaded and the HUD steps
- **THEN** no variant line is said and the map page names the island "El banco de arena"

#### Scenario: Solo reads the ford's sign
- **GIVEN** a 1-player run, offline, on the twin bars, standing at the sign on the ford's north bank
- **WHEN** they press interact
- **THEN** the note shows the ford's words in full
