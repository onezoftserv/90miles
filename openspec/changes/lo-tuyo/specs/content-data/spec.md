## ADDED Requirements

### Requirement: Sound food only
A `HAS_ITEM` condition and a `TAKE_ITEM` effect SHALL have a `sound_only` flag, off by default: on, units gone podrido are neither counted nor taken. The item tag `CATCH` marks the raw catch that salt keeps (raw fish, lobster, raw crab); it is appended after `SECRET`, so every saved tag keeps its number.

#### Scenario: One player with a rotten and a sound stack
- **GIVEN** one offline player with 1 podrido raw fish in one slot and 1 sound raw fish in another
- **WHEN** a use with `sound_only` counts and takes 1 raw fish
- **THEN** it counts 1 and takes the sound one
