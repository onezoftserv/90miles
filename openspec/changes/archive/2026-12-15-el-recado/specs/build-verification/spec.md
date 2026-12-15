## ADDED Requirements

### Requirement: The run bot reads the norte
The run bot's careful policy SHALL, by default (`norte_read`), once the sky's norte level is 1 or more, not set a solar still whose first cup (`still_sun_s` of sun) would come after the grey sky (`NorteTuning.seconds_to_clouds` for the spawner's stay, stage and party), and wait for a still's next cup only when it comes before the grey sky as well as before nightfall. `--norte-read=0` on `run_bot_table` turns this off. Other policies never read the norte. With exactly 1 player, offline, the same holds.

#### Scenario: A still the clouds would stop
- **GIVEN** a careful solo bot on island 3 after the norte's first level, 120 s before the grey sky, with a nailon and a jug
- **WHEN** it would set its still
- **THEN** it does not, and does not try again on that island

#### Scenario: The rusher does not read it
- **GIVEN** a rusher bot with `norte_read` on and the norte at level 1
- **WHEN** it weighs a still's cup
- **THEN** the seconds to the clouds read INF
