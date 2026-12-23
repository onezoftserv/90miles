## ADDED Requirements

### Requirement: No sun under a closed sky
While the weather lets no direct sun through (its `direct_sun` is false: the squall, the fog, the hurricane), no player SHALL count as in direct sun, on land or on a deck at sea: Calor falls as in the shade, thirst drains at its resting rate, no sunburn starts or is held at full, and wet clothes do not dry by the sun. The warning before a squall is still a clear sky, and the norte's grey sky changes no meter. With exactly 1 player, offline, the same holds.

#### Scenario: Solo at noon in a squall
- **GIVEN** one offline player on an open beach at noon with Calor 90
- **WHEN** a squall blows for 20 s
- **THEN** their Calor is lower than 90, they have neither sunstroke nor sunburn, and their thirst fell at the resting rate

#### Scenario: Solo when the sun comes back
- **GIVEN** the same player
- **WHEN** the squall gives way to the trade wind
- **THEN** their Calor rises again
