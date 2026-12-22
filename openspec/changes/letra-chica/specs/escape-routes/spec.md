## MODIFIED Requirements

### Requirement: The tiger rams a launching raft
While el tigre hunts on the island (not driven off and not dead) within its hearing radius of a raft's launch point, a raft that launches there SHALL set out with the integrity it had and SHALL carry one pass of hers at sea: a shark pass at the crossing tuning's `boss_pass_at_s` (or just after a squall's blow or the coast guard cutter's window it would meet, so that her fin shows only once the cutter is done), warned like any shark pass and shooed by the same hold, which unshooed SHALL take her vessel damage from the vessel instead of a reef shark's hit. No rock, debris or flotsam SHALL come within `boss_pass_clear_s` of her pass. The lashings floor SHALL read the integrity the raft launched with, before her pass. A launch out of her hearing radius, or while she is driven off, SHALL carry no pass of hers. Her pass SHALL be named as hers on the crossing's line, on every peer (the play state's "boss"). The raft's launch prompt SHALL say she would follow while she hunts within her hearing radius of the raft. Other vessels are not followed. Solo: the lone player's launch follows the same rule, and one rider can shoo her.

#### Scenario: Launch while it is gone
- **GIVEN** el tigre driven off
- **WHEN** the party launches the raft
- **THEN** the crossing starts with the raft's full integrity and carries no pass of hers

#### Scenario: Solo, a launch she hears sets out whole
- **GIVEN** a 1-player run on island 5 with el tigre hunting 5 tiles from a raft at 100, offline
- **WHEN** the player launches the raft
- **THEN** the launch prompt warned "La Jefa ronda: te va a seguir" first, the crossing starts at 100 and its plan holds her pass

#### Scenario: Solo, out of her earshot
- **GIVEN** a 1-player run on island 5 with el tigre hunting beyond her hearing radius of the raft
- **WHEN** the player launches the raft
- **THEN** the prompt adds no warning and the crossing carries no pass of hers

#### Scenario: Solo, shooed or not
- **GIVEN** a 1-player crossing carrying her pass on a raft at 100
- **WHEN** the rider shoos her fin before the strike
- **THEN** the raft keeps 100; unshooed it falls to 75 and still counts as having set out whole for the lashings floor

#### Scenario: Solo, the cutter comes first
- **GIVEN** a 1-player crossing whose cutter sweeps at the time her pass would come
- **WHEN** her pass is placed
- **THEN** it comes after the cutter's window by at least the shark's warning, so the rider who hides does not have to rise to shoo her

#### Scenario: A cutter that stays in port
- **GIVEN** a crossing whose cutter stays in port
- **WHEN** her pass is placed
- **THEN** it comes at `boss_pass_at_s`
