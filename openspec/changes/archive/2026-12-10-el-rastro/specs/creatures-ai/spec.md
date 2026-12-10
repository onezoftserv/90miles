# Spec Delta

## ADDED Requirements

### Requirement: The hutía
The hutía SHALL be a creature file with the PASSIVE_FLEE behavior and no damage. It stays where it is until it notices a living player within its sight radius (one and a half times that for a running player); a crouching, crawling or diving player is never noticed. It then flees straight away from the nearest noticed player, on dry land only, at its own speed (faster than a walk, slower than a run). Drawn its leash from where the flight began, or with no step left to take, it cowers where it stands for its `retreat_time_s`, then may flee again. Its interaction is the catch: a hold of `interact_hold_s` in reach, or a press with a tool whose capability the tool verb table lists for the kind `catch` (the cast net, the snare), which wears the tool once. A catch pays its `loot` to the catcher and removes it. Solo: one offline player catches it by crouching up to it, by running it to its leash, or with the net; cornering on open sand, which takes two, is never required.

#### Scenario: Solo walker and solo croucher
- **GIVEN** a hutía and one offline player 3 tiles from it
- **WHEN** the player crouches for 1 s, then stands
- **THEN** it does not move while they crouch, and bolts away from them, staying on land, once they stand

#### Scenario: Solo runs it down
- **GIVEN** one offline player running two tiles behind a hutía
- **WHEN** it has run its leash
- **THEN** it cowers and stays put; a completed hold beside it gives the player 1 raw hutía and it is gone

#### Scenario: Cornered against the water
- **GIVEN** a hutía in a corner of sand with water on two sides and one offline player walking at it
- **WHEN** it has no step left
- **THEN** it cowers in the corner and never enters the water

#### Scenario: The net
- **GIVEN** one offline player crouched beside a hutía with the cast net in hand
- **WHEN** they read the prompt
- **THEN** it says "Enredar" and takes no hold
