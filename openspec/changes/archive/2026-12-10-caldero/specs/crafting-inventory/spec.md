# Spec Delta

## ADDED Requirements

### Requirement: The pot
A pot (`caldero`, the remainder of an eaten can) SHALL be set on any lit fire, a ground fire included, by a player who has it in their hand, with one press and no workbench. While it stands there, a press with an ingredient in hand SHALL put one unit of it in (one use of an item with uses), up to the table's most (3). With at least the table's least (2) in it and either nothing in hand or a full pot, holding interact for the table's cook time (4 s) SHALL cook: the host reads the dish and its units from the cook tags of what went in (`game/resources/caldero.tres`), gives them to the cook (what they cannot carry lies by the fire) and empties the pot, which stays on the fire. With nothing in hand and less than a cook in it, or once the fire is out, a press SHALL give back what is raw in the pot as it went in and then the pot. A fire that leaves nothing SHALL leave the pot and what was in it on the ground when it goes out. With any other item in hand the pot SHALL offer nothing, so the fire's own prompts answer. The pot and what is in it are host state every client sees; a client never cooks. One offline player does all of it alone.

#### Scenario: Solo cooks on a reef
- **GIVEN** one offline player on a generated reef with no workbench, standing at a fogatica they lit, carrying the pot, 1 raw crab, 1 raw fish and 1 salt
- **WHEN** they press with the pot in hand, then with the crab, the fish and the salt in hand, and then hold interact 4 s with nothing in hand
- **THEN** nothing is cooked at 3.5 s; at 4 s they carry 2 sancocho salao, the crab, the fish and the salt are gone, and the pot still stands on the fire

#### Scenario: A tool in hand leaves the fire alone
- **GIVEN** a pot with 2 fish in it on a lit fire and a player with a knife in hand
- **WHEN** they look at the fire
- **THEN** the pot offers nothing and the fire's put-out prompt answers

#### Scenario: A fogatica dies under the pot
- **GIVEN** a pot with 1 fish and 1 salt in it on a fogatica
- **WHEN** the fogatica goes out
- **THEN** the pot, the fish and the salt lie on the ground where it stood

### Requirement: Dishes come from cook tags
What a mix becomes SHALL be read from a data table, never from a recipe per dish. Each ingredient row gives an item its cook tags; a FOOD item with no row counts as plain food; an item of the identify game, a dish of the pot and anything that is not food and has no row never go in. The dish rows are tried in order and the first whose `all_of`, `any_of` and `none_of` tags match the mix is the dish; a matching row gives one unit per ingredient of substance. Any other mix, and any mix a *podrío* unit went into, SHALL give one unit of the bad dish, which still restores hunger but less than half of a good serving. Shipped rows: a seasoning with catch, meat or plain food gives sancocho sazonao (Ánimo); salt with catch, meat or plain food gives sancocho salao (keeps at least twice as long); fruit with no catch, meat or salt gives compota (cools); catch, meat or plain food with no fruit gives sancocho. No dish carries a chance of poison.

#### Scenario: Salt keeps, seasoning cheers, fruit cools
- **WHEN** the table is asked for fish + salt, fish + sea grapes, and mango + coconut
- **THEN** it answers sancocho salao, sancocho sazonao and compota

#### Scenario: A bad mix still feeds
- **WHEN** a solo player cooks fish with mango, or fish and salt where the fish was podrío
- **THEN** they get 1 mazacote, which restores 12 hunger against the sancocho's 38

#### Scenario: The pot does not play the identify game
- **GIVEN** a player with an unnamed plant in hand at a pot on a lit fire
- **THEN** the pot does not offer to take it
