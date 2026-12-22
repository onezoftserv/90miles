## ADDED Requirements

### Requirement: Taking a companion along
A companion who joins on a talk SHALL join only when a player says so. The first talk plays the greeting and the `join` lines, which say what they do and what they ask, and ends with two choices: "Vente conmigo" ("Come with me") and "Todavía no" ("Not yet"). The first makes the host bring them into the party from where they stand; the second, or leaving the question unanswered, changes nothing: they stay standing. Each later talk of a player who has heard the deal SHALL play one `join_again` line with the same two choices. One who was never taken along never joined: going on without them is no loss, costs no Ánimo and is not in the ending. A `join` state with no choices joins as its lines are said. A companion who joins by a meal or by a favour keeps that rule. In a party anyone may say yes, and an answer after they joined does nothing. With exactly 1 player, offline, the one player answers.

#### Scenario: Solo, not yet
- **GIVEN** one offline player who has just heard El Chino's deal
- **WHEN** they pick "Todavía no", or walk away from the question
- **THEN** he stays where he stands and nobody has joined

#### Scenario: Solo, asked again
- **GIVEN** that player
- **WHEN** they talk to him again and pick "Vente conmigo"
- **THEN** he said one short line, his standing figure goes and he walks after them

#### Scenario: Going on without him
- **GIVEN** one offline player who never said yes
- **WHEN** they leave the island
- **THEN** no companion was lost and no left-behind flag is set

#### Scenario: Two answers
- **GIVEN** a host and a client who both have the question open (with 1 player there is one answer)
- **WHEN** both pick "Vente conmigo"
- **THEN** the companion joins once

## MODIFIED Requirements

### Requirement: Papo joins by the wreck
Papo SHALL stand beside the launch on an island 3 or later that offers the `wreck_repair` route, at most once a run, on the same spot on every peer. The first talk SHALL play his greeting and joining lines to the player who talked, which end with the question of taking him along ("Taking a companion along"), and on a yes he SHALL join the party: his standing figure goes on every peer and his body appears beside the spot on every peer, a joiner included. His lines, spawn rule, meters, skill, flask and ending roles SHALL be data (`resources/npcs/papo.tres`, `dialogue/papo_*.tres`). It works the same for one offline player.

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on island 3, a reef that offers the wreck
- **WHEN** they talk to Papo
- **THEN** they hear his greeting and his offer, and on "Vente conmigo" he walks after them

#### Scenario: No wreck, no Papo
- **GIVEN** a reef that does not offer the wreck
- **WHEN** it loads
- **THEN** Papo does not stand there

### Requirement: Dayana on a reef cay
Dayana SHALL stand on the reef cay of islands 3 to 5 that the lot picks for her (chance 0.6), a few tiles from the landing, at most once a run. The first talk SHALL play her greeting and joining lines which end with the question of taking her along ("Taking a companion along"), and on a yes she SHALL join the party with her broken ankle. As she says her deal, one aloe SHALL be laid on dry ground within 10 tiles of her, since a reef has none of its own. Her lines, spawn rule, status, skill and ending roles SHALL be data (`resources/npcs/dayana.tres`, `dialogue/dayana_*.tres`).

#### Scenario: A lone balsero meets her
- **GIVEN** one offline player on the reef cay the lot picked for her
- **WHEN** they talk to Dayana
- **THEN** they hear her greeting and her deal, and on "Vente conmigo" she limps after them

#### Scenario: The aloe she asks for
- **GIVEN** one offline player on the reef cay the lot picked for her
- **WHEN** she asks for an aloe and a rag
- **THEN** one aloe lies a short walk from where she stood

### Requirement: El Chino on the coast cay
El Chino SHALL stand on island 2, the coast cay, when the companion lot picks him (chance 0.6), on the nearest scrub cell a player can walk to from the landing, at most once a run. A spawn rule MAY name terrains to stand on, and then the NPC SHALL stand only on a cell of those terrains. The first talk SHALL play his greeting and joining lines which end with the question of taking him along ("Taking a companion along"), and on a yes he SHALL join the party. His lines, spawn rule, skill, fear and ending roles SHALL be data (`resources/npcs/el_chino.tres`, `dialogue/el_chino_*.tres`).

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on the coast cay in a run whose lot picked him
- **WHEN** they talk to the man crouched in the scrub
- **THEN** they hear his greeting and his warning about fire, and on "Vente conmigo" he walks after them

### Requirement: Doctor Alfredo on the rocks
Doctor Alfredo SHALL stand on island 5 or 6, a reef cay, when the companion lot picks him (chance 0.2), on the free rock cell nearest the landing that a player can walk to, at most once a run. The first talk SHALL play his greeting and joining lines which end with the question of taking him along ("Taking a companion along"), and on a yes he SHALL join the party. He SHALL not run. His lines, rule, skills, need and ending roles SHALL be data (`npcs/alfredo.tres`, `dialogue/alfredo_*.tres`).

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on his reef cay in a run whose lot picked him
- **WHEN** they talk to the old man on the rocks
- **THEN** they hear his greeting and his warning about his heart, and on "Vente conmigo" he walks after them

### Requirement: Marisol under the palm
Marisol SHALL stand on island 1, the sandbar, when the companion lot picks her (chance 0.25), on the free dry cell nearest the island's last palm that a player can walk to; an island with no palm SHALL use the landing rule. The first talk SHALL play her greeting and joining lines which end with the question of taking her along ("Taking a companion along"), and on a yes she SHALL join the party. Her thirst SHALL drain at 1.5 times the players' rate. Her lines, rule, needs and ending roles SHALL be data (`npcs/marisol.tres`).

#### Scenario: A lone balsera meets her
- **GIVEN** one offline player on the sandbar in a run whose lot picked her
- **WHEN** they talk to the woman under the palm
- **THEN** they hear her greeting and her warning that she cannot swim, and on "Vente conmigo" she walks after them

### Requirement: Tania by the observation post
Tania SHALL stand on island 2, the coast cay, when the companion lot picks her (chance 0.35), on the free dry cell nearest the island's hut (the observation post) that a player can walk to from the landing, at most once a run. A spawn rule MAY ask to stand by the hut; an island with no hut SHALL use the landing rule. The first talk SHALL play her greeting and joining lines which end with the question of taking her along ("Taking a companion along"), and on a yes she SHALL join the party. Her lines, spawn rule, skills, need and ending roles SHALL be data (`resources/npcs/tania.tres`, `dialogue/tania_*.tres`).

#### Scenario: A lone balsero meets her
- **GIVEN** one offline player on the coast cay in a run whose lot picked her
- **WHEN** they talk to the woman by the post
- **THEN** they hear her greeting and her warning that she will not be captured, and on "Vente conmigo" she walks after them

### Requirement: El Viejo Tomás at the empty raft
El Viejo Tomás SHALL stand at the reef's empty raft on island 3, 4 or 5 when the companion lot picks him (chance 0.2), at most once a run. The first talk SHALL play his greeting and joining lines which end with the question of taking him along ("Taking a companion along"), and on a yes he SHALL join the party. He SHALL walk at half speed and drink 1.3 times a companion's thirst. His lines, rule, skill, need and ending roles SHALL be data (`npcs/tomas.tres`, `dialogue/tomas_*.tres`).

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on his reef cay in a run whose lot picked him
- **WHEN** they talk to the old man at the empty raft
- **THEN** they hear his greeting, which starts with a year, and on "Vente conmigo" he walks after them

### Requirement: Yusnavy on the rocks of a reef cay
Yusnavy SHALL stand on the reef cay of islands 4 to 5 that the companion lot picks for him (chance 0.35), on the nearest rock cell a player can walk to from the landing, at most once a run. The first talk SHALL play his greeting and joining lines which end with the question of taking him along ("Taking a companion along"), and on a yes he SHALL join the party. His lines, spawn rule, skill, status and ending roles SHALL be data (`resources/npcs/yusnavy.tres`, `dialogue/yusnavy_*.tres`).

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on the reef cay the lot picked for him
- **WHEN** they talk to the man on the rocks
- **THEN** they hear his greeting and his offer of stones and the rope, and on "Vente conmigo" he walks after them
