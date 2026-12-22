## ADDED Requirements

### Requirement: Writing with a gamepad
A gamepad's accept button on a text field (the first-launch name, the name in Ajustes, the host's address) SHALL open letters on the screen over that window. The D-pad walks them and goes round the edges; A writes one; X deletes, Y leaves a space and Start is "Listo", which the field takes as Enter; B returns to the field with what is written and closes nothing else. The D-pad and X go on while held. The hint names the buttons as the gamepad in use prints them. An address has no space key. A keyboard's keys write in it too. A field never grows past its length.

#### Scenario: A name from the couch
- **GIVEN** a fresh install, offline, with exactly 1 player holding a gamepad
- **WHEN** they press A on the name, write "Ñico" and press Start
- **THEN** the window closes and the player is called "Ñico"

#### Scenario: Back to the field
- **GIVEN** the letters open over the name window
- **WHEN** the player presses B
- **THEN** the field has the focus with what was written, and the name window is still open

### Requirement: The last address
The join screen SHALL open with the address this install tried last, kept with its settings and never sent anywhere. At a keyboard the field has the focus with the address selected; with a gamepad "Conectar" has it. A stored value that is not a well-formed address is dropped.

#### Scenario: The same friend tomorrow
- **GIVEN** a player who joined "192.168.1.20" yesterday
- **WHEN** they open "Unirse" and press Enter or A
- **THEN** the game connects to "192.168.1.20"

### Requirement: Letters apart in the large font
The headings' and the large text's font SHALL draw "fi", "fl" and "ff" as separate letters.

#### Scenario: Anfitrión
- **WHEN** a heading reads "IP del anfitrión"
- **THEN** its "f" and its "i" are two letters
