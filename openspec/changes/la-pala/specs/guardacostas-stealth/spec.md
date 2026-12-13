# Spec Delta

## MODIFIED Requirements

### Requirement: Hidden states
A player SHALL be hidden from a patrol's sight while crouching on brush, while on mangrove in any posture, while on a roofed cell (a hut or post the island marks) in any posture, while standing in a dug pit (crafting-inventory "The shovel-oar's pit") in any posture, or while diving (at most 5 s). A hidden player's spot meter never fills. In weather that disables sight (fog) no player can be spotted by sight. Each Stealth level adds 1 s to the player's spot time, up to +3.

#### Scenario: Crouching in mangrove
- **GIVEN** a player crouching on a mangrove tile
- **WHEN** a searchlight cone covers them
- **THEN** they are hidden and are not spotted

#### Scenario: Standing in mangrove
- **GIVEN** a player standing upright on a mangrove tile at night
- **WHEN** a searchlight cone covers them for 5 s
- **THEN** they are hidden and are not spotted

#### Scenario: Standing in the hut
- **GIVEN** a solo player standing upright inside the sandbar's hut at night
- **WHEN** a searchlight cone covers them for 5 s
- **THEN** their spot meter stays at 0 and the hidden mark shows over them

#### Scenario: Standing in a pit
- **GIVEN** a solo player standing upright in a pit they dug on open sand
- **WHEN** their movement is stepped on land
- **THEN** they are hidden, and one step out of the pit they are not

#### Scenario: Crouch-walking through scrub
- **GIVEN** a solo player crouch-walking across scrub at night
- **WHEN** a cone covers them for 5 s and they then step onto sand still inside it
- **THEN** their spot meter stayed at 0 on the scrub and starts filling on the sand

#### Scenario: Diving under the light
- **GIVEN** a solo swimmer inside a cone at night with 1 s on their spot meter
- **WHEN** they dive and stay under for 4 s
- **THEN** their meter did not fill while they were under, and fills again once they surface inside the cone

#### Scenario: Fog hides everyone
- **GIVEN** night in weather that disables sight and a solo player standing on open beach
- **WHEN** a boat laps the island
- **THEN** no light is drawn and the player is never spotted

#### Scenario: Stealth adds time
- **GIVEN** a player with Stealth level 2, standing in a lit cone at night
- **WHEN** they stay lit
- **THEN** they are not spotted at 3.5 s and are spotted at 4 s; at Stealth level 5 they would be spotted at 5 s
