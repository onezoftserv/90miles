## MODIFIED Requirements

### Requirement: Night darkness
In the dark phases of `light_tuning.tres` (the night) each peer's screen SHALL be darkened by `darkness` (0.8) everywhere except within `night_sight_tiles` (2.5) of that peer's own living player and within the pool of each lit fire (its company radius) and each lit light (lamp, torch, raft lamp, flare), with the dark coming on over `edge_tiles` in `edge_steps` hard steps. The dark comes down slowly, by the clock alone: a `dusk_share` of it over the last `dusk_s` seconds of the phase before, all of it by `close_s` seconds into the night, and it opens again over the first `open_s` seconds after it, never faster than `fade_s` for the whole of it. A picture that comes up (a run's first one, or what a fade has covered) SHALL be at once as dark as that, with no dark seen closing or opening behind the fade; and one that comes up in those `open_s` seconds is clear from the start, as a run's first morning is, which no night came before. While it closes the player's own circle closes too, from `dusk_sight_tiles` to `night_sight_tiles`. It is drawing only: the host never asks what a player could see, HUD layers are not darkened, and nothing a player may do changes. A lone player's screen follows the same rule.

#### Scenario: A lamp shows more than bare eyes
- **GIVEN** one offline player at night
- **WHEN** they take a lit chismosa in hand
- **THEN** the clear places are a 2.5-tile circle on the player and the lamp's 3.5-tile pool

#### Scenario: The dark forbids nothing
- **GIVEN** a pick-up 12 tiles from a player at night, in the dark
- **WHEN** the player's interaction reaches it
- **THEN** it is taken

#### Scenario: The night closes in
- **GIVEN** one offline player on an island in the last seconds of dusk
- **WHEN** the night begins and `close_s` seconds pass
- **THEN** the dark deepens and the circle closes a little at a time, and then they are `darkness` and `night_sight_tiles` exactly, until the dawn

#### Scenario: A peer that joins at dusk
- **GIVEN** a host in the last seconds of dusk
- **WHEN** a client joins
- **THEN** both screens are as dark as each other, for both read the same clock

#### Scenario: Solo, a run's first picture
- **GIVEN** one offline player
- **WHEN** they start a new run, whose clock begins at 06:00
- **THEN** the island is clear from the first picture and never darkens before the dusk

#### Scenario: Solo, gone on with at night
- **GIVEN** one offline player whose kept run stands at 23:00
- **WHEN** they go on with it
- **THEN** the first picture is as dark as the night, and nothing is seen closing in
