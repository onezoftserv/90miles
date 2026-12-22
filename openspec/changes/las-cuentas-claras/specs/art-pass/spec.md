## ADDED Requirements

### Requirement: The game's own lines and the engine in the credits
The credits screen SHALL open, above every pack, with the game's own lines in the shown language: whose it is, that artificial intelligence helped make it, and that it is a work of fiction. It SHALL close, after the fonts, with Godot Engine and the whole text of its licence.

#### Scenario: The first lines and the last
- **GIVEN** exactly 1 player, offline, on the credits screen
- **WHEN** its text is read top to bottom
- **THEN** it begins with whose the game is, the AI line and the fiction line, and ends with Godot Engine's licence word for word

#### Scenario: In English
- **GIVEN** the language set to English
- **WHEN** the screen opens
- **THEN** the game's own lines are the English ones

## MODIFIED Requirements

### Requirement: Credits list every pack used
`game/assets/CREDITS.md` and the game's credits data SHALL list every pack and recording whose files are tracked, with pack, author, licence, source and whether the files were modified, and the data SHALL list the engine. Each CC-BY pack SHALL carry its required wording: "DawnLike" by DragonDePlatino with the palette by DawnBringer; "Tiny, Tiny Heroes - Animals" by Kacper Woźniak (thkaspar); "Kyrise's Free 16x16 RPG Icon Pack" © 2018 by Kyrise.

#### Scenario: Every CC-BY pack credited
- **GIVEN** tracked files from DawnLike, Tiny, Tiny Heroes - Animals and Kyrise's icons
- **WHEN** the credits check compares the `License.txt` files with the credits data and `CREDITS.md`
- **THEN** each of the three has an entry in both with its author, "CC BY 4.0" and its source page, and the check passes

#### Scenario: A CC-BY pack without its credit
- **GIVEN** a tracked folder whose `License.txt` says CC BY and no credits entry for that pack
- **WHEN** the credits check runs
- **THEN** it fails and names the pack

#### Scenario: The recordings
- **GIVEN** the three Freesound recordings the game plays
- **WHEN** the credits check reads the sounds' `License.txt` files
- **THEN** each has an entry with its author and its page
