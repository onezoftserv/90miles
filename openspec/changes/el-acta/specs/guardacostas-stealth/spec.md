## MODIFIED Requirements

### Requirement: Capture outcome
On a whole-party capture on an island (solo: the only player), `la_captura` SHALL play with Rodríguez. If the persuasion check passes, the party is released at the next island. Otherwise the party restarts the previous island, each player keeping their items except fire sources (items that can light a fire); keepsakes are always kept. On an island visit that a whole-party capture began (a restart or a release) and that no crossing has left since, a capture whose check fails does not send the party back again: it follows A second capture on one visit. A whole-party capture during the final crossing follows Capture on the final crossing instead. A captive taken while a player is still free follows Taken captives. Every outcome ends with Rodríguez saying he is off to port, and The patrol stands off after a capture follows. (Changes docs/GAME_DESIGN.md §9.)

#### Scenario: Persuasion succeeds
- **GIVEN** every player is captured, and a captured Médico has morale 65
- **WHEN** the `la_captura` scene plays with Rodríguez
- **THEN** the party is released at the next island

#### Scenario: Solo Médico talks their way out
- **GIVEN** a 1-player run on the sandbar whose only player is a Médico with morale 65
- **WHEN** a soldier captures the player
- **THEN** `la_captura` plays, the check passes and the player is released on the coast cay

#### Scenario: Solo capture fails
- **GIVEN** a 1-player run on island 3 whose only player is a Pescador with morale 40, carrying a knife, 3 rope, a lighter and the Foto de la familia keepsake
- **WHEN** a soldier captures the player
- **THEN** `la_captura` plays, the check fails (morale 40 < 60, no Maestro or Médico), and the player restarts island 2 holding the knife, the 3 rope and the Foto, without the lighter

#### Scenario: A final-crossing capture skips the scene
- **GIVEN** a 1-player run whose only player is captured during the final crossing
- **WHEN** the capture is resolved
- **THEN** `la_captura` does not play and no persuasion check is rolled

#### Scenario: A good plea outranks staying
- **GIVEN** a 1-player run restarted on the sandbar by a capture, whose player is now a Médico with morale 65
- **WHEN** a soldier captures the player again on that visit
- **THEN** the check passes and the player is released on the coast cay

## ADDED Requirements

### Requirement: The patrol stands off after a capture
After a whole-party capture's outcome, the patrol boats SHALL stay in port for their patrol's `capture_standoff_s` (the patrol boat: 300 s): on the island a restart or a release lands the party on, from its landing; on the island A second capture on one visit sets the party down on, from the scene's end. While a patrol is in port none of its boats is on the island, so nothing laps, shines a light, lands a squad or sees a launch, by day or night. When the time is up each boat comes onto the island as on a fresh island, its horizon warning first: boats held from the island's start roll their chance and count from the patrol's own stream then, so the same boats come as would have; boats that left come back as many as they were. A patrol with no stand-off (0) is never held. The same holds with 1 player.

#### Scenario: Solo restart with the boat in port
- **GIVEN** a 1-player run on the sandbar, captured with the check failing
- **WHEN** the player lands on the sandbar again
- **THEN** no patrol boat is on the island and a launch by day is not seen; 300 s later the boat comes onto the island with its horizon warning, and by day it sees a launch again

#### Scenario: Released onward, the next cay's boats are in port
- **GIVEN** a 1-player run captured on the sandbar with the check passing
- **WHEN** the player lands on the coast cay
- **THEN** none of the coast cay's patrol boats is there until its stand-off ends

### Requirement: A second capture on one visit
On an island visit that a whole-party capture began and no crossing has left since (the host's run flag `ya_hay_acta`, set when a capture moves the party and cleared when a crossing ends or lands it), a whole-party capture whose check fails SHALL set the party down where it was caught: `la_captura` plays its staying outcome (Rodríguez won't sign two actas so close together), the fire sources are taken as on a return, and every living player stands on the island's landing cells, held no longer, with the island as it is (no island is loaded: its raft site, fires and pick-ups stay). It counts no island and sets `captura_previa`. The scene's end leaves nobody held at any moment, so no travel and no landing follows it. Every peer sets the same players down on the same cells. The same holds with 1 player.

#### Scenario: Solo, caught twice on the sandbar
- **GIVEN** a 1-player run restarted on the sandbar by a capture, with driftwood put into the raft site, the boat back from port, and the player carrying a lighter and 3 rope with morale 40
- **WHEN** a soldier captures the player on that visit
- **THEN** the staying outcome plays, the player stands on the sandbar's first landing cell holding the 3 rope without the lighter, the raft site still holds the driftwood, the island is the same one, and the boat is in port for 300 s

#### Scenario: A crossing closes the acta
- **GIVEN** a 1-player run restarted on the sandbar by a capture, which then crosses to the coast cay
- **WHEN** a soldier captures the player there with the check failing
- **THEN** the player restarts the sandbar as before

#### Scenario: Both peers set down
- **GIVEN** a host and a client restarted on the sandbar by a capture
- **WHEN** both are captured again on that visit and the check fails
- **THEN** on both peers both players stand on their landing cells in play, the scene has ended, and neither peer loads an island
