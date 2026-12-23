## MODIFIED Requirements

### Requirement: Change floats over the body
On a jump or a cure, every peer SHALL float a line from just above that body's head, clear of its name tag, rising for 1 s, stacked when several come at once. The lines are:
- a jump: its signed change and meter word in the meter's colour ("+15 Sed");
- a cure: "Sin " and the status ("Sin sangrado").

A line over a body on the picture SHALL be moved in when an end of it would fall off the side, so it is read whole in both languages; the lines of a body off the picture stay off it.

The lines SHALL start above any speech bubble, any interact prompt and any window of the HUD that stands where they would be drawn, so none is written over; with no room for them above, inside the picture, they SHALL rise from under the body to its feet, and with words there too they stay over the body.

Hits and drains float nothing (owner, Q3 A, 2026-11-14). Solo shows it the same way with exactly 1 player, offline.

#### Scenario: Solo coconut floats two lines
- **GIVEN** a solo player at thirst 50 and hunger 50 with a knife and a coconut
- **WHEN** they drink the coconut
- **THEN** "+15 Sed" in Sed's blue and "+5 Hambre" in Hambre's colour float above their head and are gone 1 s later

#### Scenario: A teammate sees the float
- **GIVEN** a co-op run with Yuni hosting and Papo on a client
- **WHEN** Papo applies sábila while bleeding
- **THEN** "Sin sangrado" floats over Papo's body on Yuni's screen and on Papo's

#### Scenario: A hit floats no number
- **GIVEN** a solo player at 100 health
- **WHEN** a shark bites them for 25
- **THEN** no number floats over them; the blink, the edge flash and the bar chunk show the hit

#### Scenario: A drain floats nothing
- **GIVEN** a solo player whose thirst is 0
- **WHEN** health drains for 3 seconds
- **THEN** nothing floats over them

#### Scenario: Solo at the edge of the picture
- **GIVEN** a solo player 2 px from the left or the right edge of the picture
- **WHEN** a line floats over them
- **THEN** the whole line is on the view

#### Scenario: A drink while the body talks
- **GIVEN** a solo player whose line about the gull is still over their head
- **WHEN** they drink a coconut
- **THEN** "+15 Sed" and "+5 Hambre" rise from over the bubble and every word of the line can be read

#### Scenario: Words at the top of the picture
- **GIVEN** a solo player whose bubble stands against the top of the picture
- **WHEN** they drink a coconut
- **THEN** the lines float over the body, inside the picture

#### Scenario: Solo at sea, with a line up
- **GIVEN** a solo rider, offline, who is saying something under the crossing's line
- **WHEN** "+5 Ánimo" floats for them
- **THEN** it is written neither on their words nor on the crossing's line
