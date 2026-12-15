## ADDED Requirements

### Requirement: A boat that passes by loops with the day
A patrol whose data marks it as passing by (`passes_by`) SHALL loop with the day instead of its own period. Its loop lasts one day (720 s) whatever the Experiencia level, and its clock is the time since its pass hour (`pass_at_s` seconds after dawn). From that hour it is on the horizon for its warning, then makes one lap in sight, then stays out of sight until the same hour the next day. When the island is entered, or a squall that kept it in port lifts, during its lap, it stays out of sight until that lap would have ended, so it never comes into sight without its warning. While out of sight it SHALL see no launch at any hour. With exactly 1 player nothing differs.

#### Scenario: Away all day, on the horizon at its hour
- **GIVEN** a boat that passes by at dawn (`pass_at_s` 0) with a 15 s warning and a 45 s lap
- **WHEN** the day's clock reads 14:00, then 06:00, then 06:00 and 20 s, then 07:00
- **THEN** it is out of sight, then on the horizon, then on its lap, then out of sight again, and the next horizon warning comes at the next 06:00

#### Scenario: Landing in the middle of a pass
- **GIVEN** a party that lands while the boat's pass is under way
- **WHEN** the rest of that pass's time runs
- **THEN** the boat stays out of sight, and it comes onto the horizon at the next pass hour

#### Scenario: Away, it sees no launch
- **GIVEN** a solo run at 14:00 on an island whose only boat passes by and is out of sight
- **WHEN** the player asks to launch the built raft
- **THEN** the launch is not seen

### Requirement: A boat that passes by never stops
A boat that passes by SHALL never alert. A spot of a player, a swimmer seen in the water, smoke, a noise or a seen launch is a report: the boat stays on its lap, with no lock, search, chase, dock or squad. At most once a pass, a report moves the boat's alert serial (its loudhailer calls one of its give-up lines) and sets the run flag its data names (`report_flag`) on the host, so every peer reads the flag's line once. In sight it sees a launch as any patrol boat does, and its searchlight is on in the phases its data lists.

#### Scenario: Seen, it goes on
- **GIVEN** a boat on its lap and a player who is not hidden in its beam
- **WHEN** the player's spot meter fills
- **THEN** the boat is still on its lap with nobody locked, its alert serial moved by one, and the run flag of its report is set

#### Scenario: One report a pass
- **GIVEN** a boat that already reported a player in this pass
- **WHEN** it sees a swimmer and then smoke during the same pass
- **THEN** its alert serial does not move again, and on its next pass a new sighting is reported again

### Requirement: The six o'clock launch
Every lighthouse key, standard or dark, SHALL have one boat that passes by: `lancha_de_las_seis`, drawn and heard as the patrol boat, whatever the party's size. It passes at dawn (06:00) and is on the horizon for 15 s. It then makes a 45 s lap 4 tiles off the island, with its searchlight on at dawn (60° wide, 10 tiles long, sweeping over 120°). By day it sees a swimmer within 6 tiles and a fire within 6 tiles of the shore. Its report sets `lancha_seis_aviso`. It has no squad, no chase, no vigilance and no stand-off, and does not fall for flares. A player under a roof, or crouched in the scrub, is hidden from it as from any patrol. No other island has it, and every other island's patrol boats are as before.

#### Scenario: Solo, the pass at dawn
- **GIVEN** exactly one offline player on a lighthouse key at 05:50
- **WHEN** the clock passes 06:00
- **THEN** the six o'clock launch shows on the horizon, then laps the island with its light on, and is out of sight again by 07:00

#### Scenario: Solo, seen on the beach
- **GIVEN** exactly one offline player standing on the beach at dawn in the launch's beam, not hidden
- **WHEN** the beam stays on them for 2 s
- **THEN** the launch calls its report on the loudhailer and goes on round the island, and the player reads the line of `lancha_seis_aviso`

#### Scenario: Solo, under the keeper's roof
- **GIVEN** exactly one offline player under the keeper's house roof at dawn
- **WHEN** the launch's beam passes over the house
- **THEN** nothing is reported and the run flag stays unset

#### Scenario: Every peer sees it pass
- **GIVEN** a host and a client on a lighthouse key at dawn
- **WHEN** the launch makes its pass and reports the host's player
- **THEN** the client sees the boat on its lap where the host's is, and reads the report's line once
