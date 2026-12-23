## MODIFIED Requirements

### Requirement: The back of the hut's roof is shade
Wherever a building's picture shows a person who stands behind its front as inside it, that ground SHALL be under its roof to them, on every island with a building: no sun heats them and no rain wets them there, they may lie down for a siesta, for the wait for the dark and for the night as on the roof's own cells, it hides them as the hut does, and it shelters them from the hurricane. Solo the same.

#### Scenario: Solo at noon behind the hut
- **GIVEN** one offline player at noon on the row right behind the sandbar's hut
- **WHEN** 5 s pass
- **THEN** their Calor falls

#### Scenario: Two rows behind
- **GIVEN** the same player one row further north, still drawn inside the hut
- **WHEN** 5 s pass
- **THEN** their Calor falls too, and in the siesta's hours the rest button lies them down

#### Scenario: Solo in the hammock while it rains
- **GIVEN** one dry offline player two rows behind the hut's front with a squall over the island
- **WHEN** 5 s pass
- **THEN** their wetness is still 0

#### Scenario: Clear of the picture
- **GIVEN** the same player five tiles to the west, in the open
- **WHEN** 5 s pass at noon
- **THEN** their Calor rises and there is no siesta

#### Scenario: Solo, the family's house in the hurricane
- **GIVEN** one offline player coming to the family's house from the dune behind it with the hurricane blowing
- **WHEN** they reach the first row of ground where they are drawn inside
- **THEN** they are sheltered

## ADDED Requirements

### Requirement: The inside of a building is data
The ground inside a building SHALL come from data and never from its art: a house covers four rows behind its roof and, where that roof is three cells wide, a cell past each side of the first three rows; a building of another size names its cells. To everything but a player's sun, rain, rest, cover and shelter it SHALL be open ground: nothing is placed, spawned, grown or painted by it. Every peer reads the same ground from the island's text. Solo the same.

#### Scenario: What is drawn is what counts
- **GIVEN** each building as the game stands it on its island, for one player
- **WHEN** a grown person is stood on each cell of ground round it, at high tide and at low, and its picture covers half of them or more
- **THEN** that cell is under its roof, and no cell is where it covers less than a quarter of them

#### Scenario: Solo beside the hut
- **GIVEN** one offline player at noon on the cell beside the sandbar's hut
- **WHEN** 5 s pass
- **THEN** their Calor rises

#### Scenario: The island does not move
- **GIVEN** an island with a building, built with this ground and without it
- **WHEN** its pick-ups, scenery, strangers' places, hideouts, tide band, plants and painted ground are compared
- **THEN** they are the same

### Requirement: Water is never inside
Ground inside a building that the low tide dries SHALL be under its roof while it is dry, and ground that the tide or the hurricane's surge covers SHALL NOT be. A siesta, a wait or a night's sleep on the ground ends when the sea covers the cell the player lies on, and they read why. Solo the same.

#### Scenario: Solo at noon on the floor of the kiosk
- **GIVEN** one offline player at noon in a rental kiosk whose back stands in the sea at high tide
- **WHEN** they stand on the beach the low tide left inside it
- **THEN** their Calor falls, the rain does not wet them and the rest button lies them down

#### Scenario: Solo, the tide comes in
- **GIVEN** one offline player waiting for the dark on the beach under a kiosk's roof
- **WHEN** the tide comes in over it
- **THEN** they get up and read "En el agua no se duerme."

#### Scenario: Solo, the surge in the back room
- **GIVEN** one offline player waiting out the hurricane in the back of the family's house
- **WHEN** the surge covers their cell
- **THEN** they get up, and the nearest shelter is a room still dry
