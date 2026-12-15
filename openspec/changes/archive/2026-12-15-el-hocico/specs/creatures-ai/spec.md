## ADDED Requirements

### Requirement: A hit in the shark's tell
A patrol-circle-strike creature struck during its tell with a weapon one of its WEAPON_HIT → FLEE counters names SHALL leave for that counter's duration and ignore the striker that long.

#### Scenario: A spear on the nose
- **WHEN** a bleeding swimmer with a spear strikes a reef shark whose fin is up
- **THEN** it leaves, its fin goes down, and it does not strike that swimmer for 15 s

#### Scenario: The wrong weapon or too early
- **WHEN** the hit is with a knife, or before its fin rises
- **THEN** it does not leave

#### Scenario: Solo
- **WHEN** one player offline does this
- **THEN** the same happens
