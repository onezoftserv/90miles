## MODIFIED Requirements

### Requirement: Change floats over the body
On a jump or a cure, every peer SHALL float a line from just above that body's head, clear of its name tag, rising a few pixels, stacked when several come at once. A line's place is chosen once, when it is born, those born together as one block, and kept over its body until it fades: it never goes to another place, and one that comes later is written over those on show instead of pushing them. The lines are:
- a jump: its signed change and meter word in the meter's colour ("+15 Sed");
- a cure: "Sin " and the status ("Sin sangrado").

A line over a body on the picture SHALL be moved in when an end of it would fall off the side, so it is read whole in both languages; for a body off the picture a line is written where all of it can be read, or not at all.

The lines SHALL start above any speech bubble, any interact prompt and any arrow at the view's edge that points at a friend, with the name beside it, that stands where they would be drawn, so none is written over; where they would leave the picture there, or lie on a window of the HUD (the crossing's bar and its line among them), they SHALL rise from under the body to its feet, below a bubble or a prompt that is there; with no room there either they SHALL rise beside the body, on its right or else on its left, on the side where no other player stands if there is one; and with no room at all they stay over the body. A bubble, a prompt, an arrow or a window that comes over a line later SHALL find it fading: it goes in three steps within 0.15 s, where it is. When that happens in the first quarter of a second of its life, before anybody can have read it, it is born once more, in a place clear of what came.

Hits and drains float nothing (owner, Q3 A, 2026-11-14). Solo shows it the same way with exactly 1 player, offline.

#### Scenario: Solo coconut floats two lines
- **GIVEN** a solo player at thirst 50 and hunger 50 with a knife and a coconut
- **WHEN** they drink the coconut
- **THEN** "+15 Sed" in Sed's blue and "+5 Hambre" in Hambre's colour float above their head and are gone 1.4 s later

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

#### Scenario: Solo, something is said after the drink
- **GIVEN** a solo player over whose head "+15 Sed" and "+5 Hambre" have floated for half a second
- **WHEN** they say a line there
- **THEN** both texts are gone 0.15 s later, and until then stay where they were

#### Scenario: Solo, one change after another
- **GIVEN** a solo player over whose head "+15 Sed" floats
- **WHEN** "+5 Ánimo" comes half a second later
- **THEN** it is written over "+15 Sed", which does not move but for its own rise

#### Scenario: Solo, words over and under the body
- **GIVEN** a solo player with a card right over their head and a line of their own under their feet
- **WHEN** "+17 Sed" floats for them
- **THEN** it rises beside them, clear of both, and stays on that side until it fades

#### Scenario: A friend just past the edge
- **GIVEN** a friend 4 px past the left edge of the picture, with an arrow and their name there
- **WHEN** "-1 Cuchillo" floats over them
- **THEN** it is written whole on the picture, on neither the arrow nor the name

### Requirement: Floats of two bodies side by side
When the lines born over one body would be drawn on those over another, they SHALL be written higher, all together, so that every line has a row of its own (9 px), and stay there. When two bodies come together with lines over both, the lines of the later of the two in the session's order SHALL fade where they would be drawn on the other's. Lines that do not touch do not change. With exactly 1 player nothing changes.

#### Scenario: A wave over two riders
- **GIVEN** two players 12 px apart
- **WHEN** both lose 9 energy at once
- **THEN** both "-9 Energía" can be read, one row over the other, until they fade

#### Scenario: Alone
- **GIVEN** a run with exactly 1 player, offline
- **WHEN** a line floats over them
- **THEN** it rises from right over their head

### Requirement: Floats can be read
A change float SHALL show whole, outline included, for the first 60% of its 1.4 s, then fade out, unless something is written over it meanwhile ("Change floats over the body"), and SHALL rise fastest at first and slow down (ease-out).

#### Scenario: Halfway
- **WHEN** a float is halfway through its time
- **THEN** it is fully opaque and has made three quarters of its rise
