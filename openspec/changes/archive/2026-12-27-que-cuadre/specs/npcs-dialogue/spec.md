## ADDED Requirements

### Requirement: A friend reads who was robbed
When the smugglers shove off after emptying somebody's bag, every other player on the island SHALL read who it was, by name, and, when they are on their feet with something in the bag, that they can share ("La lancha sin luces dejó a Yuni sin na' en la jaba y se fue. Comparte lo tuyo."), in place of the notice that the crew left, which the robbed player reads. Whoever died, lies on the ground, is held or carries nothing reads who it was and no more, and whoever is off the island reads nothing. When they took nothing from anybody, everybody reads the crew's notice. With exactly 1 player, offline, the crew's notice is the only one.

#### Scenario: One of two
- **GIVEN** Yuni marked by the crew with two ropes in the bag, and Papo far away with a coconut in his
- **WHEN** they rob her and leave
- **THEN** Papo reads that they cleaned out Yuni, and Yuni that they left

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, robbed
- **THEN** they read that the crew left

### Requirement: A talk outlives an invitation
When somebody who is talking to a player joins the party, because another player invited them or because this one has just won them over with a meal or a favour, the talk SHALL go on to its last line on that player's screen. It closes for the reasons it had before (a blow, the ground, a screen, walking off), and when its speaker leaves the island. With exactly 1 player, offline, the same: whoever invites has heard it all by then, and Yunior's and Ramón's answers, which come as they join, are read whole.

#### Scenario: Invited while he talks
- **GIVEN** Papo reading the second of three lines of Old Tomás
- **WHEN** Yuni says "Vente conmigo"
- **THEN** Papo can read the third

#### Scenario: Won over by a meal
- **GIVEN** exactly one player, offline, who gives Yunior a cooked fish
- **WHEN** he joins, saying that he goes along
- **THEN** the player reads his answer to its last line

#### Scenario: Whoever leaves
- **WHEN** the one who talks shoves off
- **THEN** the talk closes

### Requirement: Told in a talk, not shouted after it
News a companion told a player in a talk SHALL NOT be called out over that companion's head on the same island. Another companion may still call it, and that one may on the next island, to whoever has not heard it. With exactly 1 player, offline, a companion already never repeats a piece of news to the same player.

#### Scenario: Yuni has just heard it
- **GIVEN** Tania telling Yuni in a talk that she did a favour and did not post it
- **WHEN** Papo, who has not heard it, walks up to Tania
- **THEN** Tania does not say it over her head, and says it if he talks to her

### Requirement: The informer who has already reported
A first talk with the informer after he has reported the party SHALL say that he has, and that a tribute still brings his hand down, and SHALL NOT offer to look away in exchange for one as if in time. The tribute's rules are the same. With exactly 1 player, offline, the same.

#### Scenario: Met too late
- **GIVEN** exactly one offline player whom Eusebio saw and reported before they talked
- **WHEN** they talk to him for the first time
- **THEN** he introduces himself, says that he has already raised his hand and that a little something lowers it
