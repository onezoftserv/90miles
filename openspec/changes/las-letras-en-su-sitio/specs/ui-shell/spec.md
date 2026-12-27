## ADDED Requirements

### Requirement: A meter's row comes when it matters and stays
Beside "Rows that rest hide", a row of the meters' window that comes on show SHALL stay for 8 s at least, in the player's own seconds however fast a night runs. The Ánimo row SHALL NOT come for a loss while morale is 95 or more, unless the player hallucinates, carries a mourning, is alone in the dark or is being told what a rest did to it. With exactly 1 player, offline, the rows follow the local player's meters.

#### Scenario: Solo, a small loss at the top
- **GIVEN** one offline player with morale 100 and the Ánimo row hidden
- **WHEN** morale falls to 96
- **THEN** no row comes
- **AND** when it falls to 94 the row comes

#### Scenario: Solo, a row that came
- **GIVEN** one offline player whose Ánimo row has just come at 94
- **WHEN** morale is back at 100 one second later and rests
- **THEN** the row stays until 8 s after it came at least, and hides once it has rested as "Rows that rest hide" says

### Requirement: Sleep comes and goes with its dark
When this peer's own player lies down, the interact prompt and the hints SHALL be gone from the picture before it darkens, with exactly 1 player too. What is drawn over closed eyes (the sleeper's picture, the hour, what they do, the bars, the way up, the "z") SHALL come up with the dark and go down with the light, in the fade's own steps, never whole over a picture that is still seen. The standing hint about resting, and the line that says what woke them, wait for the light. A cover that comes in that moment and is not theirs (the run's end, a trip) ends it: their lines do not come back under it. To everything that asks, the lines are there from the first frame of the rest and gone from the first frame on their feet. With no fade on the screen they show whole.

#### Scenario: Solo lies down
- **GIVEN** one offline player beside a pick-up, with its prompt on show
- **WHEN** they lie down to sleep
- **THEN** no frame of the darkening picture has the prompt, and halfway through the dark the lines are half there

#### Scenario: Solo gets up
- **GIVEN** that player asleep, the screen covered
- **WHEN** they press a key
- **THEN** the picture of the sleeper and the lines thin out in steps while the island comes up, and are gone when it is clear

#### Scenario: Solo, the run ends as they get up
- **GIVEN** that player with their eyes half open
- **WHEN** the screen covers for the run's end
- **THEN** no line of their sleep is drawn again, neither as it covers nor as it clears
