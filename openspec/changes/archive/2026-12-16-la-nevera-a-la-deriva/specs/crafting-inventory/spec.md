## ADDED Requirements

### Requirement: A can of beer
The game SHALL have a can of beer (`cerveza`, "Lata de cerveza", no brand on it): a drink that stacks 4 and weighs 0.4, found only sealed in the floating cooler (island-generation "The floating cooler"), never laid as a pick-up, never in a trader's goods. Drinking it takes 1.5 s and uses up the can: the drinker's thirst rises by 5 at once and falls by 5 again 60 s later (it does not quench), and every living player within 3 tiles of the drinker, the drinker included, gains 10 Ánimo (crafting-inventory "A meter effect for the players nearby"): one can goes round. With exactly 1 player the drinker alone gains the 10 Ánimo.

#### Scenario: Solo, the beer
- **GIVEN** one offline player with thirst 50 and Ánimo 40 holding a can of beer
- **WHEN** they drink it
- **THEN** their thirst is 55 and their Ánimo 50 at once, the can is gone, and 60 s later thirst has lost 5 more than the normal drain alone would take

#### Scenario: The can goes round
- **GIVEN** a host who drinks a can of beer with a client 2 tiles away and another client 5 tiles away
- **WHEN** the drink is done
- **THEN** the host and the near client gain 10 Ánimo, and the far client gains nothing

#### Scenario: Only in the cooler
- **GIVEN** the game's content
- **WHEN** every chain, POI, layout and trader is read for where a can of beer is laid or sold
- **THEN** none lays or sells it, and the floating cooler's set piece holds one
