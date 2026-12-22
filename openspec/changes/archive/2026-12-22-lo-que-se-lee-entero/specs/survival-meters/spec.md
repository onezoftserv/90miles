## MODIFIED Requirements

### Requirement: Waiting for the dark
By dawn, day or dusk, while the island's raft is built and a patrol boat would see it launch (the rule of the goal row's "Espera la noche pa' zarpar"), a player SHALL be able to lie down with the rest button on a shaded land cell and wait. In the siesta hours the siesta comes first. The wait gives nothing and takes nothing of its own: thirst, hunger, the weather, the patrols and every other clock run through the same seconds. It needs no teammate: one offline player waits alone. Outside the hours of siesta, wait and sleep, the refusal says when: before noon how long until the siesta, after it how long until night.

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
- **THEN** they stay on their feet and read "Todavía no: la siesta empieza en 4h."

#### Scenario: Too thirsty to wait
- **GIVEN** one offline player waiting for the dark
- **WHEN** their thirst comes down to 20
- **THEN** they get up, before the thirst costs any health

#### Scenario: Too late for a siesta
- **GIVEN** one offline player at 17:30 in shade with no raft built
- **WHEN** they press rest
- **THEN** they stay on their feet and read "Todavía no: se duerme de noche (en 3h)."
