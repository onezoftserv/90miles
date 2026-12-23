## ADDED Requirements

### Requirement: The other language on the first window
The first launch's name window SHALL offer the game's other language with one button, named in that language. Pressing it SHALL change the window and the title at once, save the choice, keep the name being written and give the name field the focus back.

#### Scenario: An English speaker, solo
- **GIVEN** a fresh install, offline, with exactly 1 player who has typed "Dana"
- **WHEN** they press "Language: English" and then Enter
- **THEN** the window asked "What's your name?", the name is "Dana", and the title reads in English now and on the next launch

#### Scenario: Spanish first
- **GIVEN** a fresh install on a computer set to English
- **WHEN** the title shows
- **THEN** the window reads in Spanish, with "Language: English" beside "Listo"
