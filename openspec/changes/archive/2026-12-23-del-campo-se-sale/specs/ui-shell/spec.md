## ADDED Requirements

### Requirement: Leaving a text field with the keyboard
In every text field of the menus (the name on the first launch and in "Ajustes", the address in "Unirse" and in the invitation), while it is being written in, Down and Up SHALL move the focus to what is under or over the field, if anything is, and what is written SHALL stay. Coming back to the field with an arrow key, it SHALL be written in again at once, after what was there. Esc SHALL go back from the window at the first press, as in every other window. A word that an input method is still composing keeps its keys. Solo: the one player meets it on the first launch.

#### Scenario: Solo, an English speaker on the first launch
- **GIVEN** one offline player at the window that asks for a name, the caret in the field
- **WHEN** they press Down and then Right
- **THEN** the button of the other language is focused and what they had written is still there

#### Scenario: Esc in "Ajustes"
- **GIVEN** "Ajustes" opened from the title, the caret in the name
- **WHEN** Esc is pressed once
- **THEN** the window closes and the name written is kept
