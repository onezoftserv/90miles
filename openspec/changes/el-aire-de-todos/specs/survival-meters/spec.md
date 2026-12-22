## MODIFIED Requirements

### Requirement: A background's manía
Each background SHALL have exactly one mild drawback in its data. A meter manía (`meter_drain_per_min`) takes that many extra points a real minute from the named meter while the player is on an island and standing (not down, captive, taken or dead); the host applies it. It is wear, not an effort: the energy it takes does not end a breather or start its wait again ("Catching your breath"). A meter manía bound to dry land (`drain_away_from_water_tiles` above 0) takes nothing while a water cell (deep, shallows or brackish) lies within that many tiles of the player's cell, their own cell included; the host looks again every 0.5 s, so a tide that comes in or goes out counts. The Pescador's is bound to 3 tiles. A work manía (a BUILD_SPEED or REPAIR_SPEED modifier below 1) makes that player's bench and building work, or their raft mends, take longer by that factor. A player with no background has none. The manía applies to a lone offline player as to anyone; it needs no teammate.

#### Scenario: A solo Mecánico sweats
- **GIVEN** one offline Mecánico standing on an island
- **WHEN** 60 s pass
- **THEN** they have lost 0.6 more thirst than a player with no background would

#### Scenario: A Médico mends slower, and only mends
- **GIVEN** a Médico and the 10 s mend and the 20 s rope twist
- **WHEN** their times are read
- **THEN** the mend takes 13.3 s and the twist 20 s

#### Scenario: The Pescador by the water
- **GIVEN** one offline Pescador on an island
- **WHEN** 60 s pass with water 2 tiles away, 60 s standing in the shallows, then 60 s with no water within 3 tiles
- **THEN** his Ánimo is unchanged after the first two minutes and 0.5 lower after the third

#### Scenario: Solo, the Ex-militar catches his breath
- **GIVEN** one offline Ex-militar on an island with energy 0, whose manía takes 1 energy a minute
- **WHEN** he stands still for 30 s
- **THEN** he has about 12 energy, half a point less than a Pescador would, and the breather goes on

### Requirement: Catching your breath
A player who keeps their hands off the controls (no move direction, interact not held) SHALL start a breather after `breather_delay_s` (5 s): energy then comes back at `breather_energy_per_s` (0.5 per second) up to `breather_energy_cap` (25), and never past the starving cap. The player may stand on land or float in the water; a breather SHALL NOT run while they swim under their own power, craft, ride a crossing, lie downed, stand in a last stand, are held captive, or lie in a siesta or asleep (rest-and-sleep gives its own energy). Any energy spent, a move direction or a held interact SHALL end the breather and start the wait again; energy an oficio's manía wears away is not spent, so every oficio gets its breath back. The ordinary drains (thirst, hunger, heat) go on during it. The three numbers are data in `survival_tuning.tres`; a delay or a rate of 0 turns the rule off. Only the host runs it; energy reaches clients as it always does. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, out of strength with nothing to eat
- **GIVEN** one offline player on land with energy 0 and no food
- **WHEN** they stand still for 5 s, then 20 s more
- **THEN** energy is 0 after the 5 s and 10 after the rest, and they walk instead of crawling

#### Scenario: The cap
- **GIVEN** a player with energy 24 standing still
- **WHEN** 60 s pass
- **THEN** energy is 25

#### Scenario: Never lowers
- **GIVEN** a player with energy 60 standing still
- **WHEN** 60 s pass
- **THEN** energy is 60

#### Scenario: Effort starts the wait again
- **GIVEN** a player with energy 0 who has stood still for 4 s
- **WHEN** they take a step, then stand still for 4 s
- **THEN** energy is still 0

#### Scenario: Floating
- **GIVEN** a player in the water with energy 0 and no move direction
- **WHEN** 15 s pass
- **THEN** energy is 5

#### Scenario: Not on a crossing
- **GIVEN** a player riding a crossing with energy 0 and hands off the controls
- **WHEN** 30 s pass
- **THEN** energy is 0

#### Scenario: Starving
- **GIVEN** a player with hunger 0 (starving cap 50) and energy 0, standing still
- **WHEN** 120 s pass
- **THEN** energy is 25

#### Scenario: A manía is not an effort
- **GIVEN** one offline player of an oficio whose manía wears energy, with energy 0
- **WHEN** they stand still for 90 s
- **THEN** energy has come back up to the cap of 25 and stays there
