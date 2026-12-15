## MODIFIED Requirements

### Requirement: Patrol data
Each patrol kind's numbers and lines SHALL be data in its creature file: the loop's period, horizon warning, lap, hull offset and boat counts; the cone's width, length, sweep speed and arc; the spot time, fill and drain; the trigger distances; the alert's length and search sweep; the loudhailer lines in Spanish and English; the phases it is on duty (`active_phases`); its own dice stream (`dice_stream`); and its hull art (`hull_frames`). A patrol with no searchlight phases needs no cone or range. A new patrol kind with the existing behavior needs no script edit.

#### Scenario: Retuned by data
- **GIVEN** a copy of the patrol boat's file with a 45° cone and a 90 s lap
- **WHEN** a solo island is set up with it
- **THEN** its boat sweeps a 45° cone and laps the island in 90 s, with no script changed

#### Scenario: The patrol boat passes the content check
- **GIVEN** the game's content
- **WHEN** the content check runs
- **THEN** the patrol boat's file loads with its patrol part and no problems

#### Scenario: A patrol without a searchlight passes the content check
- **GIVEN** the jet-ski's file, with no searchlight phases and no cone
- **WHEN** the content check runs
- **THEN** it reports no problems

## ADDED Requirements

### Requirement: A patrol on duty by phase
A patrol whose data names active phases SHALL be on duty only in those phases. Off duty it is in port, as in a squall: out of sight, with no light, dropping any chase, seeing no launch, giving no motor cue; coming back on duty it starts its loop with its horizon warning. Tania's forecast times only patrols with no active phases. A patrol with its own dice stream rolls its chance, count and spots from the run seed, the island and the stream's name, so it never changes the rolls of the island's other patrols. The same holds with 1 player.

#### Scenario: Off duty at night
- **GIVEN** a 1-player run on the coast cay at night with a jet-ski
- **WHEN** a whole loop runs with the player swimming on its loop
- **THEN** the jet-ski is never in sight and the player is never spotted

#### Scenario: Own dice
- **GIVEN** a run seed and the coast cay
- **WHEN** the jet-ski's stream and the island's patrol stream are drawn
- **THEN** the jet-ski's draws are the same each time for that seed and island, and apart from the launch's

### Requirement: The jet-ski patrol
The coast chain SHALL have the jet-ski patrol (`jet_ski`, "La moto") on 60 % of islands, by day only: speed 8 tiles/s, a 90 s loop (10 s on the horizon, a 40 s lap 3 tiles off the hull), no searchlight and no squad. In sight, it spots a swimmer in open water within 10 tiles and chases them at its own speed; reaching them it hauls them aboard, which is a capture (`la_captura` with Rodríguez). A swimmer who dives breaks the chase into a search. A player on land is never spotted by it. (Implements docs/BESTIARY.md #34.)

#### Scenario: Solo swimmer hauled
- **GIVEN** a 1-player run on the coast cay at midday with the jet-ski on its lap
- **WHEN** the player swims in open water 7 tiles from it
- **THEN** it spots the player at once, chases, and hauls the player aboard as a captive

#### Scenario: Solo diver gets away
- **GIVEN** a 1-player run on the coast cay by day, the jet-ski chasing the swimming player
- **WHEN** the player dives
- **THEN** the chase breaks into a search and the player is not hauled

#### Scenario: Solo on the beach
- **GIVEN** a 1-player run on the coast cay by day
- **WHEN** the player stands on the beach nearest the jet-ski for a whole loop
- **THEN** the player is never spotted and the jet-ski never lights a beam
