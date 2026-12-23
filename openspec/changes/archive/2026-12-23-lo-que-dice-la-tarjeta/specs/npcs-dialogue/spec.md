## MODIFIED Requirements

### Requirement: Papo's flask
A companion MAY carry a flask (Papo 100 units, Dayana and El Chino 60), full when it joins. Papo's thirst SHALL drain at the players' base rate ×1.5, the others' at the base rate. At or under thirst 60 a companion takes a 20-unit swig from its flask, at 0 thirst it loses health, and at 0 health it dies and lies where it fell. A player holding something its flask takes (every fresh water: rain, still or well water, boiled water and the water pouch, these two for as much as a cup of rain; a coconut, suero; rum only for Papo) SHALL get a prompt to fill it, and the hold pours one unit in, never past the flask's size. A flask MAY carry a full and a dry aura: while Papo's flask holds a drink he keeps players near him company, and while it is dry he sinks the Ánimo of every player within 6 tiles by 0.1 a second. A flask with no aura of its own SHALL leave the companion's own aura on (Dayana's and El Chino's company), and a fear aura SHALL still come first. A dry flask SHALL make the badge say "El pomo vacío" unless thirst is at or under its line.

#### Scenario: A dry flask
- **GIVEN** one offline player beside Papo, whose flask is empty
- **WHEN** Ánimo is worked out
- **THEN** it sinks, and his badge says "El pomo vacío"

#### Scenario: A cup of rain
- **GIVEN** one offline player holding a cup of rain beside Papo with a dry flask
- **WHEN** they hold interact on him
- **THEN** the cup is gone and his flask is half full

#### Scenario: Dayana drinks the cup she is handed
- **GIVEN** one offline player holding a cup of rain beside Dayana, whose flask is dry and whose thirst is 30
- **WHEN** they hold interact on her
- **THEN** the prompt read "Darle agua a Dayana", the cup is gone, she drinks from the flask until her thirst is over 60, and she still keeps the player company

#### Scenario: A full flask outlasts the old clock
- **GIVEN** Dayana or El Chino with a full flask and no water handed over
- **WHEN** 1,250 seconds pass
- **THEN** they are alive, where a dry flask would have killed them

#### Scenario: A full flask takes no more
- **GIVEN** one offline player holding a coconut beside Dayana, whose flask is full
- **WHEN** they hold interact on her
- **THEN** the prompt does not offer water, the coconut stays in hand and she says her flask is full

#### Scenario: Solo, boiled water
- **GIVEN** one offline player holding a cup of boiled water, or a water pouch, beside El Chino with a dry flask
- **WHEN** they hold interact on him
- **THEN** the prompt read "Darle agua a El Chino", it is gone and his flask has 50 units

### Requirement: Feeding a companion
A player holding food at a living companion's talk point SHALL get the prompt "Darle de comer a <name>" ("Feed <name>"), unless a cure or its pill is in hand; what its flask takes (a coconut) is drink, never food. Food from a can is handed over by a player who carries what opens it (crafting-inventory "What opens a can"); without it there is no such prompt, the row over the companion says what is missing and nobody turns the can down. The hold SHALL, on the host, take one unit from the held slot and raise the companion's hunger by the hunger it gives a player, capped at 100; the companion says a `fed` line and nothing else of the food applies to it. What the food leaves (the empty can, the conch's shell) is the player's. Solo: a lone player feeds from their own bag.

#### Scenario: A cooked fish for Papo
- **GIVEN** one offline player holding a cooked fish beside Papo at hunger 20
- **WHEN** they hold interact on him
- **THEN** the fish is gone, his hunger is 55 and he says a fed line

#### Scenario: The prompt
- **GIVEN** a player holding a cooked fish beside El Chino
- **WHEN** the prompt shows
- **THEN** it reads "Darle de comer a El Chino"

#### Scenario: A coconut is drink
- **GIVEN** Papo at hunger 20 with a full flask
- **WHEN** one offline player holds a coconut out to him
- **THEN** the coconut stays in the bag, his hunger stays 20 and he says his flask is full

#### Scenario: Solo, a can for El Chino
- **GIVEN** one offline player holding a can of meat beside El Chino at hunger 20
- **WHEN** they carry no opener and look, and then carry a knife and hold interact on him
- **THEN** first the prompt is the talk's, with "Te falta con qué abrir la lata."; then the can is gone, his hunger is 50, he says a fed line, the knife wore by one use and the empty can is the player's

### Requirement: What a companion will not eat
A companion SHALL take nothing and say a line when it is fed: at or over its block's `fed_full_at` (90) hunger, a `food_full` line; food that is spoiled (podrido), an unknown plant the party has not named, or food whose use can poison or hurt (an `APPLY_STATUS` effect, or a `METER_ADD` that lowers health: raw fish, raw crab; never what comes out of a can), a `food_refused` line. A refusal SHALL be true of what was held out: a `food_refused` line speaks of raw, rotten or unknown food only, never of food that is just turning, which they eat; and good food of the sea turned down for the red tide gets the `food_red_tide` line each of them has. Solo: the same.

#### Scenario: Full
- **GIVEN** Dayana at hunger 95
- **WHEN** one offline player holds a cooked fish out to her
- **THEN** the fish stays in the bag and she says she is full

#### Scenario: Raw fish
- **GIVEN** Papo at hunger 10
- **WHEN** a player holds a raw fish out to him
- **THEN** the fish stays in the bag and he turns it down

#### Scenario: An unknown plant
- **GIVEN** a hungry companion and a player holding a noni the party has not named
- **WHEN** they hold it out
- **THEN** it stays in the bag and the companion turns it down

#### Scenario: Solo, the red tide
- **GIVEN** one offline player on an island with the red tide, holding a fresh roasted fish out to El Chino
- **WHEN** he turns it down
- **THEN** he speaks of the red tide, and says nothing of raw or rotten
