# Spec Delta

## ADDED Requirements

### Requirement: Placed one-shots
`AudioManager.play_sfx_at(id, db_offset, pan, pitch)` SHALL play a one-shot under the rules of `play_sfx` (the bank's level plus the offset, its repeat guard, silence and one warning for an unknown id) at `pitch` times its own pitch and heard from one side: `pan` from -1 (left) through 0 (centre) to 1 (right). A sound off centre plays on a side bus that sends to the effects bus, so the volume setting still governs it; a centred one stays on the effects bus. The service reports each placed play (`sfx_placed`) with what was asked for, so checks need no audio device.

#### Scenario: A sound from the left
- **GIVEN** the standard sound bank
- **WHEN** `play_sfx_at(&"oar_stroke", -6.0, -0.5, 1.0)` is called
- **THEN** it is reported once with those values, its voice is on the side bus at the bank level minus 6 dB, and the side bus's panner is at -0.5

#### Scenario: Unknown or guarded
- **GIVEN** the same bank
- **WHEN** an id the bank does not list is placed, or the same id twice inside its repeat interval
- **THEN** the first reports nothing and the second reports once
