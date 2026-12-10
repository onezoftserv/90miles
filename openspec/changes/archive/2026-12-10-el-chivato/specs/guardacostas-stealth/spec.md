# Spec Delta

## ADDED Requirements

### Requirement: Informing brings the patrol sooner
When an informer's grace ends unpaid the host SHALL bring the patrol sooner by the patrol's own means: every patrol boat of that island that is away is put at the start of its approach (its loop clock), and an island whose patrol roll left it without a boat gets the boats its own patrol rule names. From then on, until he is paid or the day changes, the informer SHALL make a noise at his position every `signal_every_s` seconds of radius `signal_noise_tiles`, which patrols hear by the existing noise trigger (a boat in sight, a radius at least the patrol's minimum) and answer as they answer any noise. The run flag `chivato_informed` SHALL be set. The informer adds no new trigger and never reports a position himself. A lone player faces the same patrol as any party.

#### Scenario: Solo, unpaid, the boat comes now
- **GIVEN** one offline player on the informer's island whose patrol boat is away with most of its loop left
- **WHEN** his grace ends unpaid
- **THEN** the boat is at the start of its approach on that tick and the run flag is set

#### Scenario: An island the roll left empty
- **GIVEN** the informer's island rolled no patrol boat
- **WHEN** he informs
- **THEN** the island has the boats of its own patrol rule

#### Scenario: His signal is an ordinary noise
- **GIVEN** he has informed and a boat is in sight
- **WHEN** 20 s pass
- **THEN** a noise of 12 tiles was made at his position and the boat heard it by the noise trigger

#### Scenario: A late tribute
- **GIVEN** he has informed
- **WHEN** a player pays the tribute
- **THEN** no further signal is made that day
