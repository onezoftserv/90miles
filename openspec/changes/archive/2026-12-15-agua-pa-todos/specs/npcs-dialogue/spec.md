## MODIFIED Requirements

### Requirement: Papo's flask
A companion MAY carry a flask (Papo 100 units, Dayana and El Chino 60), full when it joins. Papo's thirst SHALL drain at the players' base rate ×1.5, the others' at the base rate. At or under thirst 60 a companion takes a 20-unit swig from its flask, at 0 thirst it loses health, and at 0 health it dies and lies where it fell. A player holding something its flask takes (rain, still or well water, a coconut, suero; rum only for Papo) SHALL get a prompt to fill it, and the hold pours one unit in, never past the flask's size. A flask MAY carry a full and a dry aura: while Papo's flask holds a drink he keeps players near him company, and while it is dry he sinks the Ánimo of every player within 6 tiles by 0.1 a second. A flask with no aura of its own SHALL leave the companion's own aura on (Dayana's and El Chino's company), and a fear aura SHALL still come first. A dry flask SHALL make the badge say "El pomo vacío" unless thirst is at or under its line.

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
