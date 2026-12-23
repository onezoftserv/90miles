## ADDED Requirements

### Requirement: Eyes close together
While this peer's own player rests (asleep, in a siesta, waiting or in the family's bed) and somebody of the party on the island is still up, the screen SHALL not be covered: the player sees the island and the HUD, and a small window under the goal reads "Con un ojo abierto…", the party count with who is missing, and how to get up. Once the whole party rests the cover closes as "Eyes closed" says, and it clears again if somebody gets up. No action prompt shows over a player who rests. Drawing only: what the rest gives, what ends it and the pace of the clock do not change. Solo the whole party is one player, so the cover closes at once.

#### Scenario: One friend still works
- **GIVEN** a host on their feet and a client who lies down to sleep
- **WHEN** the client's player is asleep
- **THEN** the client's screen shows the island and reads "Con un ojo abierto…" and "1 de 2 durmiendo. Falta" with the host's name

#### Scenario: The last one lies down
- **GIVEN** that client, asleep with one eye open
- **WHEN** the host's player lies down too
- **THEN** both screens are covered and read "Durmiendo…", and the night runs faster

#### Scenario: Solo
- **GIVEN** a solo run, offline, with exactly 1 player under the hut at night
- **WHEN** they lie down to sleep
- **THEN** the screen is covered at once and reads "Durmiendo…"
