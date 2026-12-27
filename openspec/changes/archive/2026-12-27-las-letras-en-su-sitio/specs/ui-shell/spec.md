## ADDED Requirements

### Requirement: A meter's row comes when it matters and stays
Beside "Rows that rest hide", a row of the meters' window that comes on show SHALL stay for 8 s at least, in the player's own seconds however fast a night runs. The Ánimo row SHALL NOT come for a loss while morale is 95 or more, unless the player hallucinates, carries a mourning, is alone in the dark, has a friend who is down or is being told what a rest did to it. With exactly 1 player, offline, the rows follow the local player's meters.

#### Scenario: Solo, a small loss at the top
- **GIVEN** one offline player with morale 100 and the Ánimo row hidden
- **WHEN** morale falls to 96
- **THEN** no row comes
- **AND** when it falls to 94 the row comes

#### Scenario: Solo, a row that came
- **GIVEN** one offline player whose Ánimo row has just come at 94
- **WHEN** morale is back at 100 one second later and rests
- **THEN** the row stays until 8 s after it came at least, and hides once it has rested as "Rows that rest hide" says

#### Scenario: Two friends, one of them down
- **GIVEN** two players by day, the one who stands with morale 100
- **WHEN** the other falls, too far off to be company
- **THEN** the Ánimo row comes with "cayó alguien" beside it

### Requirement: Sleep comes and goes with its dark
When this peer's own player lies down, the interact prompt and the hints SHALL be gone from the picture before it darkens, with exactly 1 player too. What is drawn over closed eyes (the sleeper's picture, the hour, what they do, the bars, the way up, the "z") SHALL come up with the dark and go down with the light, in the fade's own steps, never whole over a picture that is still seen. The standing hint about resting, and the line that says what woke them, wait for the light. When a friend gets up and this player stays lying there, the lines over their closed eyes give way at once to the small window of "Con un ojo abierto…". A cover that comes in that moment and is not theirs (the run's end, a trip) ends it: their lines do not come back under it. To everything that asks, the lines are there from the first frame of the rest and gone from the first frame on their feet. With no fade on the screen they show whole.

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

## MODIFIED Requirements

### Requirement: Rows that rest hide
The Calor row SHALL be hidden while heat is 0 and not rising, and shown the moment heat is above 0. The Ánimo row SHALL be shown while morale is under 80 and while it falls fast enough for an arrow, but not for a small loss from 95 or more ("A meter's row comes when it matters and stays"), and once shown it SHALL stay while morale climbs; it hides once morale is 80 or more, 6 s have passed since it last moved and it has been on show for 8 s. A wear too slow for an arrow (an oficio's manía) does not bring it back at 80 or more. Salud, Sed, Hambre and Energía always show, as do the status rows while they apply. The meters window is as tall as the rows on show and never wider than 132. With exactly 1 player, offline, the rows follow the local player's meters.

#### Scenario: A rested player
- **GIVEN** a solo player, offline, with exactly 1 player, at the run's start in the shade
- **WHEN** the HUD is drawn
- **THEN** the meters window shows Salud, Sed, Hambre and Energía and is 132 by 46

#### Scenario: Heat returns the row
- **GIVEN** the same player, who steps into the sun
- **WHEN** heat rises above 0
- **THEN** the Calor row shows at once as the last meter row, and hides again once heat is back at 0 and has stopped falling

#### Scenario: Morale falling above 80
- **GIVEN** a solo player, offline, with exactly 1 player, alone at night with morale 90
- **WHEN** morale falls
- **THEN** the Ánimo row shows, stays while morale is under 80, and hides again 6 s after its last move once morale is 80 or more

#### Scenario: Status rows under four bars
- **GIVEN** a solo player, offline, with exactly 1 player, who bleeds with heat 0 and morale 100
- **WHEN** the HUD is drawn
- **THEN** "Sangrando" shows under Energía
