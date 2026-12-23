## ADDED Requirements

### Requirement: The player's guide travels with the copy
The zip SHALL carry the player's guide in Spanish (`GUIA.txt`) and in English (`GUIDE.txt`), as plain text made from `docs/release/guide.es.md` and `guide.en.md` when the copy is built. Both SHALL say the same things in the same order, tell no surprise of the run, and quote the menus with the words each language shows. One player offline SHALL find what they need without reading the part about friends.

#### Scenario: The zip opens on a computer with only Notepad
- **WHEN** a copy is built and its zip is opened
- **THEN** `GUIA.txt` and `GUIDE.txt` lie beside `LEAME.txt`, with Windows line ends, no Markdown marks and no line over 92 letters

#### Scenario: A button is renamed
- **WHEN** a menu's text that the guide quotes changes in either language
- **THEN** the build tools' tests fail and name the words that no menu says any more
