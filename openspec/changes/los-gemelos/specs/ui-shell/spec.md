# Spec Delta

## ADDED Requirements

### Requirement: Telling the twin bars
On a run whose island 1 drew the twin bars, this peer's own player SHALL say "Dos bancos y un canal por el medio... Aquí alguien se va a mojar." ("Two bars and a channel down the middle... Somebody's getting wet here.") once, as any variant's line is told, and the map page names the island "Los bancos gemelos" ("The twin bars") with the twin bars' description. A run that starts on the crescent says no variant line. The sign on the ford's north bank reads "Por aquí se cruza seco cuando la marea 'tá baja. Si 'tá alta, arrastra los pies, que el canal 'tá lleno de rayas." ("You cross here dry when the tide's out. When it's in, shuffle your feet: the channel's full of stingrays."). With exactly 1 player, offline, the lone player says the line and reads the sign.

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
