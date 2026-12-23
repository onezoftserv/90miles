## ADDED Requirements

### Requirement: A use that waits for something names it
When the use button is refused because of a condition of the item in hand, the notice row SHALL say what the use waits for, and SHALL NOT read a bare "Ahora no se puede.". A use that takes other things from the bag names those still missing, by the items' own names, for each use of the item that waits only for things from the bag ("Te falta: chismosa seca, o madera de la costa y trapo."). A use that waits for a weather names the weather, unless it starts a way off that this island does not have: then it says that it is no good here. The words are worked out on the player's own screen, and nothing is sent. Exactly 1 player, offline, the same.

#### Scenario: Solo, sugar with nothing to stir it into
- **GIVEN** one offline player with sugar in hand and no cup of rainwater
- **WHEN** they press the use button
- **THEN** the notice reads "Te falta: vaso de agua de lluvia." and the sugar stays

#### Scenario: Only what is still missing
- **GIVEN** a player with the fuel drum in hand and a rag in the bag
- **WHEN** they press the use button
- **THEN** the notice names the empty chismosa, or the driftwood, and not the rag

#### Scenario: Every item of the game
- **GIVEN** one offline player on dry land by day
- **WHEN** each item of the game, alone in the bag, is used
- **THEN** none of them answers "Ahora no se puede."

### Requirement: A use that leaves the island says so and is held
An item whose use starts a way off the island SHALL name it on the bag line by where it takes the player ("Irse a nado" for the binoculars, "Zarpar" for the sail board), and the use SHALL be a hold of 1.5 s, as the other ways off are. A tap changes nothing and reads that the key is held. Exactly 1 player, offline, the same.

#### Scenario: Solo, a tap to look through the binoculars
- **GIVEN** one offline player, rested, on a clear day, with the binoculars in hand
- **WHEN** they tap the use button
- **THEN** they are still on the island, and the notice says to hold it

#### Scenario: Solo, held
- **WHEN** they hold it for 1.5 s
- **THEN** they swim for the next cay
