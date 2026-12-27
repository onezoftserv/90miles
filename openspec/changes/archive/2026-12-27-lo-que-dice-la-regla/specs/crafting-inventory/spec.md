## MODIFIED Requirements

### Requirement: Dishes come from cook tags
What a mix becomes SHALL be read from a data table, never from a recipe per dish. Each ingredient row gives an item its cook tags; a FOOD item with no row counts as plain food; an item of the identify game, a dish of the pot and anything that is not food and has no row never go in. The dish rows are tried in order and the first whose `all_of`, `any_of` and `none_of` tags match the mix is the dish; a matching row gives one unit per ingredient of substance. Any other mix, and any mix a *podrío* unit went into, SHALL give one unit of the bad dish, which still restores hunger but less than half of a good serving. Shipped rows: a seasoning with catch, meat or plain food gives sancocho sazonao (Ánimo); salt with catch, meat or plain food gives sancocho salao (keeps at least twice as long); fruit (mango, coconut, grapefruit) with no catch, meat, plain food or salt gives compota (cools); catch, meat or plain food with no fruit gives sancocho. No dish carries a chance of poison.

#### Scenario: Salt keeps, seasoning cheers, fruit cools
- **WHEN** the table is asked for fish + salt, fish + sea grapes, and mango + coconut
- **THEN** it answers sancocho salao, sancocho sazonao and compota

#### Scenario: A bad mix still feeds
- **WHEN** a solo player cooks fish with mango, or fish and salt where the fish was podrío
- **THEN** they get 1 mazacote, which restores 12 hunger against the sancocho's 38

#### Scenario: The pot does not play the identify game
- **GIVEN** a player with an unnamed plant in hand at a pot on a lit fire
- **THEN** the pot does not offer to take it

#### Scenario: Solo, two grapefruits
- **GIVEN** one offline player at a pot on a lit fire with two grapefruits
- **WHEN** they cook them
- **THEN** they get compota, and a grapefruit with a fish gives the bad dish
