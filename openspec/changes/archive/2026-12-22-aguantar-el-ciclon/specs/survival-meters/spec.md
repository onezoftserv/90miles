## ADDED Requirements

### Requirement: Waiting out the hurricane
While the island's hurricane blows, a player on a sheltered land cell (a roof, or a pit the sea has not reached) SHALL be able to lie down with the rest button and wait it out, as "Waiting for the dark" does: nothing given, every clock running. The siesta and the night's sleep come first in their hours. It ends when the storm passes (a siesta does too, a night's sleep goes on), when the sea takes the shelter, at thirst 20, or at a threat, a hit or their own press. One offline player waits alone.

#### Scenario: Solo rides it out
- **GIVEN** one offline player under the family's roof at 11:00 with the hurricane blowing
- **WHEN** they press rest
- **THEN** the pace is 6 until it passes, and then they get up at the ordinary pace with their health as it was

#### Scenario: Out in the wind
- **GIVEN** one offline player on the open dune with the hurricane blowing
- **WHEN** they press rest
- **THEN** they stay on their feet and read "Aquí afuera el viento te lleva: busca un techo o un hueco."

#### Scenario: Still only warned
- **GIVEN** one offline player under the family's roof with the hurricane warned
- **WHEN** they press rest in the morning
- **THEN** they stay on their feet: there is a raft to tie down

#### Scenario: Three o'clock under the storm
- **GIVEN** one offline player in a siesta under a roof with the hurricane blowing
- **WHEN** the clock reaches 15:00
- **THEN** they stay down, now waiting it out

### Requirement: What refuses and what ends a wait
A wait for the dark SHALL be refused, with a line saying why, in the sun, in the water, with thirst at or under `wait_thirst_min` (20), while a raid is warned or marching or a patrol squad is out, and while the hurricane is warned; while it blows, "Waiting out the hurricane" holds. It ends at nightfall, as soon as no boat would see the launch, at thirst 20, on a threat, the hurricane's warning, a hit, or the player's own press or move, and the player reads which, except for their own press.

#### Scenario: Solo is not hurried past the warning
- **GIVEN** one offline player at 08:00 waiting for the dark on the storm cay
- **WHEN** the hurricane is warned
- **THEN** they get up, and a new wait is refused until it blows

## MODIFIED Requirements

### Requirement: Waiting for the dark
By dawn, day or dusk, while the island's raft is built and a patrol boat would see it launch (the rule of the goal row's "Espera la noche pa' zarpar"), a player SHALL be able to lie down with the rest button on a shaded land cell and wait. In the siesta hours the siesta comes first. The wait gives nothing and takes nothing of its own: thirst, hunger, the weather, the patrols and every other clock run through the same seconds. It needs no teammate: one offline player waits alone.

#### Scenario: Solo waits out the day
- **GIVEN** one offline player at 08:00 in shade with the raft built and a boat that would see it launch
- **WHEN** they press rest
- **THEN** the pace is 6 until night falls, and then they get up at the ordinary pace and read "Cayó la noche. ¡Pa' la balsa!"

#### Scenario: The sky clears the way
- **GIVEN** one offline player waiting for the dark
- **WHEN** a squall sends the patrol boats to port
- **THEN** they get up and read "Ya no hay quien te vea zarpar. ¡Arriba!"

#### Scenario: Nothing to wait for
- **GIVEN** one offline player at 08:00 in shade with no raft built
- **WHEN** they press rest
- **THEN** they stay on their feet and read "No es hora de siesta ni de dormir."

#### Scenario: Too thirsty to wait
- **GIVEN** one offline player waiting for the dark
- **WHEN** their thirst comes down to 20
- **THEN** they get up, before the thirst costs any health
