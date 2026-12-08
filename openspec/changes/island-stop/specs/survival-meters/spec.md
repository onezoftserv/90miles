## MODIFIED Requirements

### Requirement: Heat
Heat SHALL rise 0.75/s (45/min) in direct sun between in-game 10:00 and 16:00, ×2 in scorching calm; fall 0.75/s in shade, in water or outside that window; and reset to 0 at night. At 100, sunstroke: screen blur and speed −40% until heat < 60. At sea the same rules hold: a raft's toldo makes its deck shade (crossing "Toldo at sea"), and island-pressure's sea cap is off everywhere at sea, because the owner chose it "until the toldo ships" (its one switch, a negative `sea_heat_cap`). (Rates changed from +2/min and −4/min in `docs/GAME_DESIGN.md` §4; the sea cap in §4 is now off.)

#### Scenario: Sunstroke lingers
- GIVEN a player whose heat reached 100
- WHEN they move into shade and heat falls to 70
- THEN the screen blur and −40% speed still apply, and both end once heat drops below 60

#### Scenario: Midday sun
- **GIVEN** a player with heat 0 in direct sun at 10:00
- **WHEN** 120 s pass
- **THEN** heat is 90 and there is no sunstroke

#### Scenario: Scorching calm
- **GIVEN** a player with heat 0 in direct sun at 10:00 in scorching calm
- **WHEN** 70 s pass
- **THEN** heat is 100 and sunstroke has started

#### Scenario: Night resets heat
- **GIVEN** a player with heat 50
- **WHEN** night falls
- **THEN** heat is 0

#### Scenario: Solo midday at sea
- **GIVEN** a 1-player crossing launched at 11:00 in calm weather, the rider aboard a raft with no toldo with heat 40
- **WHEN** 45 s pass aboard
- **THEN** their heat reached 100 after 40 s and sunstroke has started

#### Scenario: Solo midday at sea under a toldo
- **GIVEN** the same crossing on a raft with a toldo, the rider aboard with heat 40
- **WHEN** 60 s pass aboard
- **THEN** their heat never rose, it is 0, and they have no sunstroke

#### Scenario: Boarding sunstruck
- **GIVEN** a 1-player run whose player has heat 100 and sunstroke when their raft crossing starts at 12:00, the raft with a toldo
- **WHEN** 55 s pass aboard
- **THEN** their heat is 58.75 and the sunstroke is over

#### Scenario: Back on land
- **GIVEN** a solo rider who arrived on the coast cay at 12:00 with heat 59
- **WHEN** they stand 60 s in direct sun on the beach
- **THEN** their heat is 100 and sunstroke has started
