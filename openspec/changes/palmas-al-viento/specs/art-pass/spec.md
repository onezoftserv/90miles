## ADDED Requirements

### Requirement: Palms lean in the trade wind
While the sky's current or warned weather tells `PALMS_LEAN`, every palm SHALL be drawn with its crown leaning downwind about its trunk base (the weather's `wind_push`, else its `unsteered_drift`, else east), easing in from the weather's start and out over its end and swaying a little around the lean. Its coconuts and nest SHALL lean with it, and a perched gull SHALL stay on its nest. In any other weather a palm stands upright. Drawing only; the same with exactly 1 player, offline.

#### Scenario: The brisa leans the palms east
- **GIVEN** one offline player on an island with palms, in calm weather
- **WHEN** the trade wind starts and blows for a few seconds
- **THEN** every palm's crown leans east by about the tuning's lean, its coconuts and nest with it, and its trunk base has not moved

#### Scenario: Upright again in calm
- **GIVEN** palms leaning in the trade wind
- **WHEN** the trade wind ends and calm follows
- **THEN** every palm stands upright

#### Scenario: Still air
- **GIVEN** an island in calm weather or in a squall
- **WHEN** its palms are drawn
- **THEN** no palm leans

#### Scenario: A gull on a leaning palm
- **GIVEN** a gull perched on a nest palm
- **WHEN** the palm leans in the trade wind
- **THEN** the gull's feet stay on the palm's nest point and its synced position does not move

#### Scenario: No sway with reduced flashes
- **GIVEN** "Reducir destellos" on and the trade wind blowing
- **WHEN** a palm is drawn at different moments
- **THEN** it leans by the same amount each time
