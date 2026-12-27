## ADDED Requirements

### Requirement: No raid in the hurricane
While a weather the raid's tuning names as a den weather blows (`den_weather_ids`: the storm key's hurricane), the crab nest SHALL send no wave out. The night's wait stands still and goes on after it. A wave standing at the nest goes in, and warns again from the start 20 s after the weather ends. A wave that is out is called home at once. Every other weather leaves the raid as it was. With exactly 1 player nothing differs.

#### Scenario: Solo, a night in the hurricane
- **GIVEN** a 1-player island at ramp stage 3, offline, with the hurricane blowing as night falls
- **WHEN** the raid's delay and 60 s more pass, and then the hurricane ends and the delay passes
- **THEN** no raid crab came out while it blew, and then 6 stand at the nest with their warning

#### Scenario: Solo, the storm comes in during the warning
- **GIVEN** a 1-player island whose wave stands at the nest
- **WHEN** the hurricane comes in, 120 s pass, and it ends
- **THEN** the wave went in and nobody was bitten, and 20 s after the storm it warns again for its whole time

#### Scenario: Solo, the storm comes in during the raid
- **GIVEN** a 1-player island whose wave has left the nest
- **WHEN** the hurricane comes in
- **THEN** every raid crab goes back to the nest and none is left on the island

#### Scenario: Solo, a squall holds nothing
- **GIVEN** a 1-player island with a squall blowing as night falls
- **WHEN** the raid's delay passes
- **THEN** the wave stands at the nest with its warning
