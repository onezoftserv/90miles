# Spec Delta

## ADDED Requirements

### Requirement: A loop can be heard from one side
The audio service SHALL let a caller set the side (-1 left, 0 centre, 1 right) a loop of the sound bank is heard from, before or while it plays. A loop given a side SHALL play through a bus of its own that carries one panner and sends to the loop's bank bus, so the volume setting and the mix still apply and no other sound's side moves it. Each change SHALL be reported. An id that is not a loop of the bank SHALL do nothing and warn once. Stopping every loop SHALL forget the sides.

#### Scenario: A side while playing
- **GIVEN** a loop playing in the centre
- **WHEN** it is asked to the right
- **THEN** its player is on the loop's own side bus, whose panner is to the right, and the change is reported

#### Scenario: A side before it plays
- **GIVEN** a loop that is not playing and was asked to the left
- **WHEN** it is then asked for a level
- **THEN** it starts on its own side bus

#### Scenario: Not a loop
- **GIVEN** a one-shot's id
- **WHEN** it is asked to one side
- **THEN** nothing changes and the id warns once
