## ADDED Requirements

### Requirement: Rock, paper, scissors
A player on their feet ashore MAY dare another within 3 tiles; a dare stands for 10 s, and the same player dares again no sooner than 4 s later. When the dared one takes it, both have 5 s to choose a hand. The host SHALL keep each hand to itself until both are chosen or the time is up, give one by chance to whoever did not choose, and show both to every peer at once. A draw is played again, up to three rounds. The loser then says a line; after a third draw, both go. Each of the two gains 4 Ánimo, at most once in 240 s. It ends with nothing said when one of them walks more than 3 tiles off, leaves, goes down or is hurt. It decides nothing else. Solo: there is nobody to dare, and nothing takes its place.

#### Scenario: Paper beats rock
- **GIVEN** a client who dared the host's player beside them, and the dare taken
- **WHEN** the client chooses paper and then the host rock
- **THEN** nobody sees the paper before the rock is chosen, every peer then sees both, and the host's player says a loser's line

#### Scenario: Interrupted
- **GIVEN** two players choosing a hand
- **WHEN** a crab bites one of them
- **THEN** the game is over and the keys do what they did

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline
- **WHEN** they press the give key with an empty hand
- **THEN** nothing happens
