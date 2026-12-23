## ADDED Requirements

### Requirement: A camp answers at any of its people
The talk point of a standing NPC with mates (a balseros camp) SHALL answer within reach of the one who talks and of each mate who stands in their own place, with the prompt over the nearest of them. Whatever ends the talk, a choice or a trade for being too far away is measured to the nearest of them too, and the player's figure looks at that one. A mate who is out gathering answers nowhere, and neither does the place they left, on the screen of a player who joined meanwhile too. No mate SHALL set out while a living player is within `player_gap_tiles` of their place. The pile keeps its own point. An NPC who stands alone answers from their own spot. Solo the same.

#### Scenario: Solo walks up to the other one
- **GIVEN** one offline player on the coast cay with a camp of two, the mate two tiles or more from the one who talks
- **WHEN** they stand on the mate's far side and hold interact
- **THEN** the prompt "[E] Hablar con los balseros" was over the mate, the talk opens and stays open, and what they have is traded for from there

#### Scenario: Solo, nobody there
- **GIVEN** one offline player at the place of a mate who has gone for a coconut, out of the others' reach
- **WHEN** the prompt is worked out
- **THEN** nobody is offered to talk to, and once the mate is back they are

#### Scenario: Solo, nobody walks off
- **GIVEN** one offline player beside a mate whose turn it is to gather
- **WHEN** the time to set out comes
- **THEN** the mate stays, and sets out once the player is more than 3 tiles away

#### Scenario: Joining while one is out
- **GIVEN** a host on the coast cay with a mate out for a coconut
- **WHEN** another player joins
- **THEN** on their screen the mate is where the host has it, and the place it left offers no talk

#### Scenario: Somebody alone
- **GIVEN** an NPC with no mates
- **WHEN** a player stands near them
- **THEN** they answer within the usual reach of their own spot
