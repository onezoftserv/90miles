## ADDED Requirements

### Requirement: Power nearby
A condition of kind `POWER_NEARBY` SHALL hold when a heavy find `ref_id` of the actor's island lies or is carried within `radius_tiles` of them, and SHALL be false with no session or no heavy finds. A use refused by it SHALL say that it needs a battery beside it.

#### Scenario: Solo, the wire is short
- **GIVEN** one offline player with the GPS and a truck battery five tiles away
- **WHEN** they use it
- **THEN** it is refused, nothing is spent, and with the battery one tile away the same use works
