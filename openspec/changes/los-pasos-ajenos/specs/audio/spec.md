## ADDED Requirements

### Requirement: Whoever walks near is heard
- Each peer SHALL play a step for each stride (`stride_tiles`) that somebody else walks near its own player: `boot_step` for a soldier within `boot_tiles`, and the step of the ground under them for a teammate or a companion on their feet within `friend_tiles`, `friend_db` below the listener's own. It SHALL be heard from their side and lower the farther they are, one foot unlike the other.
- The crab a dead teammate walks as SHALL be heard with `crab_feet`, a step each `crab_stride_tiles`, and what it says SHALL be played by its player's own instrument, `crab_pitch` times as high. A peer whose player walks as a crab SHALL hear the steps from where the crab is.
- Only the nearest `most_walkers` SHALL be heard. Somebody who moved more than `jump_tiles` in one frame was put there and SHALL make no step, and the first sight of anybody makes none.
- Nothing in the game hears these steps. They SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, a soldier walks past
- **GIVEN** one offline player and a soldier 5 tiles to the right
- **WHEN** he walks 4 strides, and then walks on beyond `boot_tiles`
- **THEN** four `boot_step` are heard from the right, and then nothing

#### Scenario: Solo, somebody appears somewhere else
- **GIVEN** one offline player with a soldier near
- **WHEN** he is 5 tiles away on the next frame
- **THEN** no step is heard

#### Scenario: A friend back as a crab
- **GIVEN** a party in which a dead player walks as a crab, 2 tiles to the left of a teammate
- **WHEN** it walks 3 tiles and tells a joke
- **THEN** the teammate hears 4 or 5 `crab_feet` from the left, and the joke on the dead player's instrument, higher

### Requirement: Whoever sleeps is heard
Each player asleep (a nap, the night, a bed, or waiting for the others to wake) SHALL be heard to `snore`, from where they lie, `snore_after_s` after they lay down at the earliest and then after a gap within `snore_gap_s` drawn by each peer's own dice, in the listener's own time however fast the world runs. The listener's own is lower by `own_snore_db`, and each look has a pitch of its own.

#### Scenario: Solo, a night
- **GIVEN** one offline player who lies down to sleep
- **WHEN** 40 seconds of listening pass, and they get up
- **THEN** `snore` is heard 4 to 8 times, never in the first seconds, and not again once they are up
