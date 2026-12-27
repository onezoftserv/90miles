## ADDED Requirements

### Requirement: What a site waits for comes first
While a building site has no work to do because it waits for materials and the player has none of them, nor lies a heavy find it needs beside it, a find it waits for that lies within the player's reach and fits their bag SHALL get their press before the site. With one of them in the bag, or work to do, the site SHALL get it as before. Exactly 1 player, offline, the same.

#### Scenario: Solo, a rope on the raft's site
- **GIVEN** one offline player with an empty bag, standing at an empty raft site with a rope lying on it a step away
- **WHEN** they look at the prompt
- **THEN** it offers to pick up the rope, and once it is in the bag it offers to build

#### Scenario: Something it does not ask for
- **GIVEN** the same player, with salt lying there instead
- **THEN** the prompt offers to build

#### Scenario: Work to do
- **GIVEN** a site with all its stage needs, and a plank lying on it
- **THEN** the prompt offers to build
