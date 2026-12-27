## MODIFIED Requirements

### Requirement: Waiting for the dark
By dawn, day or dusk, while the island's raft is built, or another way off is ready to leave on (ui-shell "The goal follows another way off"), and a patrol boat would see it launch (the rule of the goal row's "Espera la noche pa' zarpar"), a player SHALL be able to lie down with the rest button on a shaded land cell and wait. In the siesta hours the siesta comes first. Lying there gives `siesta_energy_per_s` (0.4) energy per second, as a siesta does, and takes nothing of its own: thirst, hunger, the weather, the patrols and every other clock run through the same seconds. It needs no teammate: one offline player waits alone. Whoever waits gets up when there is nothing to wait for any more, and is told which: that nobody would see the launch now, or, should what they waited beside be gone at that moment, that nothing is left to leave on; a lone player always reads the first. Outside the hours of siesta, wait and sleep, the refusal says when: before noon how long until the siesta, after it how long until night; and to a player whose energy a meal would do good it adds what does help meanwhile: standing still and food under 25 energy, which is as far as a stop gives, food alone above it. For whoever cannot act it names no hour; at sea it says that nobody sleeps there (ui-shell "Rest at sea says why not"). At siesta time a player under 25 energy who stands in the sun is told that a siesta wants a roof.

#### Scenario: Solo waits out the day
- **GIVEN** one offline player at 08:00 in shade with the raft built and a boat that would see it launch
- **WHEN** they press rest
- **THEN** the pace is 20 until night falls, and then they get up at the ordinary pace and read "Cayó la noche. ¡A zarpar!"

#### Scenario: Solo, tired from the build
- **GIVEN** one offline player with energy 10 waiting for the dark
- **WHEN** 40 s of the day pass
- **THEN** energy is 26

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

#### Scenario: Solo, with the skiff mended and no raft
- **GIVEN** one offline player at 08:00 in shade, no raft built, the skiff ready to leave on and a boat that would see it launch
- **WHEN** they press rest
- **THEN** they lie down and wait until night, as with the raft

#### Scenario: Solo, worn out at three in the afternoon
- **GIVEN** one offline player at 15:00 with 10 energy
- **WHEN** they press rest
- **THEN** they read "Todavía no: se duerme de noche (en 5h). Mientras, párate a coger aire y come algo."; with 60 energy it ends "Mientras, un bocao da fuerza.", and with 100 it says the hour alone

#### Scenario: What they waited beside is gone
- **GIVEN** a host and a client, one of them lying down until dark beside the raft
- **WHEN** the raft leaves the island with the other
- **THEN** the one who stayed gets up and reads "Ya no queda en qué salir, así que tampoco hay qué esperar. ¡Arriba!", and not that nobody would see them go

## ADDED Requirements

### Requirement: A grave says whose it is
The prompt of a companion's open grave SHALL name whose it is, in the language of the peer that reads it ("Cavar la tumba de Marisol", "la tumba del Viejo Tomás"), for any party size. The same with exactly 1 player, offline.

#### Scenario: Solo, at the grave
- **GIVEN** one offline player at the open grave of Marisol
- **WHEN** the prompt shows
- **THEN** it reads "[E] Cavar la tumba de Marisol"
