# Spec Delta

## ADDED Requirements

### Requirement: Tangled
A creature the host has tangled SHALL do nothing for the seconds it was given: it does not move, wind up, bite, steal, stir or wake, and its wind-up shows 0. When the time is up it carries on from the state it was in. Tangling a creature again never shortens the time it has left. Whether a creature is tangled SHALL reach every peer, which draws a net over it; the drawing changes nothing. Solo: one offline player's throw tangles by the same rule.

#### Scenario: A tangled crab waits
- **GIVEN** a raid crab tangled for 8 s next to a player
- **WHEN** 7.5 s pass
- **THEN** it has not moved or bitten; 1 s later it is free and its brain runs again

#### Scenario: A client sees the net
- **GIVEN** a host and a client looking at a crab
- **WHEN** the host tangles it
- **THEN** the client's copy of the crab is tangled
