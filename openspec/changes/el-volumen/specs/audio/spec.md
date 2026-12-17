# Spec Delta

## MODIFIED Requirements

### Requirement: Every sound sits in a mix tier
Every sound of the sound bank SHALL be in exactly one tier of `tools/audio/mix.json` and play within the tier's tolerance of its target loudness (its file's loudest 50 ms window plus its bank level). In a tier with a `sustain_max_db`, what a sound holds (its file's loudest `sustain_window_s` window, silence past its end, plus its bank level) SHALL NOT be above that ceiling. The alarm, cue, feedback and soft tiers SHALL each have a ceiling under their target.

#### Scenario: The tracked bank
- **GIVEN** the tracked bank and files
- **WHEN** `tools/audio/mix.py --check` runs
- **THEN** it reports nothing and exits 0

#### Scenario: A long sound held too loud
- **GIVEN** a cue whose file holds a two-second wash at its peak level
- **WHEN** `mix.py --check` runs
- **THEN** it fails naming the sound and what it holds, and `mix.py --apply` lowers its bank level until it holds no more than the ceiling
