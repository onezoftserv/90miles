## MODIFIED Requirements

### Requirement: Sign note
Pressing interact at a flavour sign SHALL open a sign note on this peer's HUD only; it does not pause, and the press reaches the host as an ordinary interact that changes nothing. The note is a light card with dark text (contrast 7:1 or more), as wide as its words and 240 px at most, centred under the day phase, fitted to its text: the sign's line in the game's language, word-wrapped to at most 8 lines, then "[E] Cerrar" with the device's key. Solo the same.

#### Scenario: A solo player reads the radio and walks away
- GIVEN one offline player within 1 tile of the coast cay's dead radio, language Spanish
- WHEN they press E, then walk 2 tiles away
- THEN a note opens on the press showing the radio's Spanish line wrapped to the card and "[E] Cerrar", it closes when they leave reach, and the clock kept running
