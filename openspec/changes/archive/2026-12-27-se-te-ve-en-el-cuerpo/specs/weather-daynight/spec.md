## MODIFIED Requirements

### Requirement: Night darkness
In the dark phases of `light_tuning.tres` (the night) each peer's screen SHALL be darkened by `darkness` (0.8) everywhere except within `night_sight_tiles` (2.5) of that peer's own living player and within the pool of each lit fire (its company radius) and each lit light (lamp, torch, raft lamp, flare), with the dark coming on over `edge_tiles` in `edge_steps` hard steps. The dark comes down slowly, by the clock alone: a `dusk_share` of it over the last `dusk_s` seconds of the phase before, all of it by `close_s` seconds into the night, and it opens again over the first `open_s` seconds after it, never faster than `fade_s` for the whole of it. What a fade has covered SHALL come up as dark as its hour at once, as a run's first picture does, with no dark seen closing or opening behind it. While it closes the player's own circle closes too, from `dusk_sight_tiles` to `night_sight_tiles`. The player's own circle SHALL stay when they die (a lamp in the hand goes out with them): whole, until the screen of a run that is over has closed on them, and, where the others play on, going down in steps over `last_light_s` (1 second) before the view goes to somebody else. It is drawing only: the host never asks what a player could see, HUD layers are not darkened, and nothing a player may do changes. A lone player's screen follows the same rule.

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

#### Scenario: Solo, ashore at night
- **GIVEN** one offline player who lands on an island at 23:00, from a sea whose night is lighter
- **WHEN** the travel's fade clears
- **THEN** the island is as dark as its night from the first picture, and nothing is seen closing in

#### Scenario: Solo, a death at night
- **GIVEN** one offline player with nothing lit in the hand, downed at night, whose time runs out
- **WHEN** they die and the dark closes on them
- **THEN** the circle round them is as clear as the frame before, until the screen is shut

#### Scenario: A death among others
- **GIVEN** two players at night
- **WHEN** one of them dies and the other goes on
- **THEN** on the screen of who died the circle goes down in steps over a second
