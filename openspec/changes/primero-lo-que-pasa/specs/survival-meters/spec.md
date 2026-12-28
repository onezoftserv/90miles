## MODIFIED Requirements

### Requirement: Change floats over the body
On a jump or a cure, every peer SHALL float a line from just above that body's head, clear of its name tag, rising a few pixels, stacked when several come at once. A line's place is chosen once, when it is born, those born together as one block, and kept over its body until it fades: it never goes to another place, and one that comes later is written over those on show instead of pushing them. The lines are:
- a jump: its signed change and meter word in the meter's colour ("+15 Sed");
- a cure: "Sin " and the status ("Sin sangrado").

A line over a body on the picture SHALL be moved in when an end of it would fall off the side, so it is read whole in both languages; for a body off the picture a line is written where all of it can be read, or not at all.
The lines SHALL start above any speech bubble, any call's window, any plate of what a friend points at or says, any interact prompt, any mark over a player's head (the eye that fills as somebody sees them, the rope, a friend's ring) and any arrow or sign at the view's edge (to a friend, with the name beside it; to the raft, with its picture; the smoke and the rag inland) that stands where they would be drawn, so none is written over; where they would leave the picture there, or lie on a window of the HUD (the crossing's bar and its line among them), they SHALL rise from under the body to its feet, below a bubble or a prompt that is there; with no room there either they SHALL rise beside the body, on its right or else on its left, on the side where no other player stands if there is one; and with no room at all they stay over the body whose meters the HUD shows (the local player, or the friend whom a dead player watches), and any other's are not written: over those meters they would read as theirs. Those that stay with no room SHALL still have a row each, over the ones that are up, or under them where over them is off the picture, and fade in the same three steps as soon as the meters on show are another's. A bubble, a call, a friend's plate, a prompt, a mark, an arrow, a sign or a window that comes over a line later SHALL find it fading: it goes in three steps within 0.15 s, where it is. When that happens in the first quarter of a second of its life, before anybody can have read it, it is born once more, in a place clear of what came.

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

#### Scenario: A friend under one's own meters
- **GIVEN** a co-op run, and a friend who stands where this player's meters are drawn, with no room for a line over them, under them or beside them
- **WHEN** they drink, or hand something over
- **THEN** nothing is written over this player's meters, and the friend reads their own line on their own screen

#### Scenario: Solo, under a window of the HUD
- **GIVEN** a solo player who has walked to a corner of the island, under a window of the HUD
- **WHEN** they drink a coconut
- **THEN** their lines are written over them all the same

#### Scenario: Watching a friend
- **GIVEN** a dead player who watches a friend standing under the meters window, which shows that friend's meters
- **WHEN** the friend drinks, with no room for a line over them, under them or beside them
- **THEN** "+9 Sed" is written over them

#### Scenario: Solo, seen while they are cured
- **GIVEN** a solo player with a soldier's eye filling over their head
- **WHEN** "Sin veneno" floats for them
- **THEN** it rises from over the eye, and no letter of it is drawn on the mark

#### Scenario: Solo, three changes and no room
- **GIVEN** a solo player, offline, with words over them, under them and at both sides
- **WHEN** they hand something over, eat and drink within a second
- **THEN** each change floats over them in a row of its own, and none is written on another

#### Scenario: Solo, three changes under the meters
- **GIVEN** a solo player, offline, in the corner of the island, where the picture stops and they stand under their own meters' window
- **WHEN** three things change for them, a sixth of a second apart
- **THEN** each line has a row of its own, one under the other, and all of each row is inside the picture

#### Scenario: Somebody else is watched
- **GIVEN** a dead player who watches a friend over whom "+9 Sed" is written with no room for it
- **WHEN** they turn to watch another friend
- **THEN** the line is gone 0.15 s later

#### Scenario: Solo, a companion calls out
- **GIVEN** a solo player, offline, beside a companion whose call is up
- **WHEN** they lose 5 energy
- **THEN** "-5 Energía" is written over the call or beside it, and both are read whole

#### Scenario: A friend points beside one
- **GIVEN** a friend's plate "Papo: ¡Mira! Coco" where "-5 Energía" would be written
- **WHEN** the player loses 5 energy
- **THEN** the line is written over the plate or beside it, and is read for all of its time

#### Scenario: Solo, a call comes over what changed
- **GIVEN** a solo player over whose head "-5 Energía" has floated for a third of a second
- **WHEN** a companion's call comes over it
- **THEN** the line is gone 0.15 s later

#### Scenario: Solo, under the arrow to the raft
- **GIVEN** a solo player at the foot of the picture, where the camera stops, with the arrow to the raft over their head
- **WHEN** something changes for them
- **THEN** the line lies neither on the arrow nor on the picture beside it
