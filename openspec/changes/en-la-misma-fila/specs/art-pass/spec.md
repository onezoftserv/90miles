## ADDED Requirements

### Requirement: A boat opens for who stands on its row
A boat, a dock or a deck's cabin, under which people walk and swim, SHALL turn see-through round every player, creature and thing on the ground that is past its foot or on the very row of its foot, and round nobody who stands in front of it. Drawing only, on every screen the same, and the same with exactly 1 player.

#### Scenario: Solo, the smugglers come to where one stands
- **GIVEN** one offline player on the smugglers' row, on the side their boat comes to lie
- **WHEN** the night brings them
- **THEN** the boat turns see-through round the player

#### Scenario: In front of it
- **GIVEN** the same player six pixels south of that row
- **WHEN** the boat is drawn
- **THEN** it stays whole
