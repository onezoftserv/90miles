## ADDED Requirements

### Requirement: The glass explained
On a phone played with fingers "Controles" SHALL show the glass of that phone in small, with every button that play has on it in its place and what it does in words, with no words over a button, and SHALL say how to walk, how to run and what is tapped where it is, in Spanish and in English. Opened with a gamepad or keys in hand, and on a computer, it SHALL be the list of keys and gamepad buttons.

#### Scenario: Alone in a run
- **GIVEN** exactly 1 player in a run on a phone, with no network
- **WHEN** they open "Controles" from the pause menu
- **THEN** each button they have on the glass is there with what it does, and the chat's, which they do not have, is not

#### Scenario: A phone with no bars
- **GIVEN** a screen of 1920×1080
- **WHEN** "Controles" opens
- **THEN** the buttons in the picture stand where that phone has them, over the island and not at its sides

#### Scenario: A computer
- **WHEN** "Controles" opens on Windows
- **THEN** it is the list of keys and gamepad buttons that it was
