## MODIFIED Requirements

### Requirement: Time left before dark
The clock row SHALL show the time left before night begins (20:00) beside a moon mark, or at night the time left before dawn (06:00) beside a sun mark, as a time left and never as a time of day: "en" and in-game hours rounded up ("en 3h"; "in 3h"), or "en" and in-game minutes rounded up under one hour ("en 40m"). It is cream, and orange from dusk (18:00) until night. The row keeps its width. With exactly 1 player, offline, it reads the same.

#### Scenario: Dawn is not two in the afternoon
- **GIVEN** a solo run, offline, with exactly 1 player, at 06:00 on day 1
- **WHEN** the clock row is drawn
- **THEN** it reads the moon mark with "en 14h" and "Amanecer"

#### Scenario: Late afternoon turns orange
- **GIVEN** a solo run, offline, with exactly 1 player, on day 2 at 18:30
- **WHEN** the clock row is drawn
- **THEN** it reads "Día 2", the moon mark with "en 2h" in orange and "Atardecer"

#### Scenario: Night counts to dawn
- **GIVEN** a solo run, offline, with exactly 1 player, at 05:40 on day 1
- **WHEN** the clock row is drawn
- **THEN** it reads the sun mark with "en 20m" in cream and "Noche"
