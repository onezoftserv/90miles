## ADDED Requirements

### Requirement: Nobody lies down in the hurricane's wind
While the hurricane blows, nobody SHALL lie down on a cell that does not shelter from it, by a lit fire or by the beached almendrón either, by day or by night: the rest is refused with the line that says the wind will take them, also where the sea has come in. A cell whose cover the surge will take SHALL not be refused while it is dry, but no hint SHALL offer to lie down there, since the goal sends them on. Whoever lies there as the cell stops sheltering SHALL be woken with that line; whoever the surge reaches under a roof that still shelters SHALL be woken with the line about sleeping in the water, which sends nobody out. The same with exactly 1 player, offline.

#### Scenario: Solo, by the car in the storm
- **GIVEN** one offline player by the beached almendrón while the hurricane blows, at siesta time and then at night
- **WHEN** they would lie down
- **THEN** no hint offers it, and the refusal reads "Aquí afuera el viento te lleva: busca un techo o un hueco."; on a night with no storm they sleep there

#### Scenario: Solo, the sea comes in under the roof
- **GIVEN** one offline player lying under the rental shack's roof while the hurricane blows
- **WHEN** the surge reaches their cell
- **THEN** they are awake with "En el agua no se duerme.", and the goal reads "Aguanta aquí a que pase"

#### Scenario: Solo, a pit on the beach
- **GIVEN** one offline player in a pit that the surge will fill, a second into the storm
- **WHEN** the HUD is drawn, and later the sea fills the pit
- **THEN** the goal leads to a roof and no hint offers to lie down; if they had lain down there anyway, they are woken with the wind's line, and asking again there gives the same one

## MODIFIED Requirements

### Requirement: Shade with no roof
A place whose data says that what shades its cells is open to the sky SHALL be shade and no roof to a player: whoever stands there is out of the sun and out of a patrol's sight, and may lie down to sleep there when no hurricane blows, but gets wet in the rain and is not sheltered from the hurricane or from lightning. Where another rule shelters or keeps dry whoever stands on a roofed cell, these cells are not one. The beached almendrón is one. What is placed, laid or dressed by the roofs of an island SHALL read those cells as before, so no island changes. The same with exactly 1 player, offline.

#### Scenario: Solo, by the beached car
- **GIVEN** exactly one offline player at the half-built hotel, standing by the beached almendrón
- **WHEN** the sun is up, then the rain falls, then the hurricane blows
- **THEN** they are out of the sun, then they get wet, then the wind pushes and harms them

#### Scenario: Solo, in the rental shack
- **GIVEN** the same player under the rental shack's roof
- **WHEN** the rain falls and the hurricane blows
- **THEN** they are dry and sheltered
