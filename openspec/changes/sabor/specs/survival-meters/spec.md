# Spec Delta

## ADDED Requirements

### Requirement: Sabor
A player whose background has the Ánimo skill (the Músico) SHALL carry a Sabor meter from 0 to 100, held by the host. Each second it SHALL gain 1.5 for every living teammate within 8 tiles of him who is working hard (a bench craft, a build site or a mend under way, or a paddle held on the crossing he rides) and 0.6 while he works himself. After 60 s in a row with no such work it SHALL lose 0.2 a second. A Músico who is down, captive or dead gains nothing. Every number is data (`sabor_tuning.tres`). Solo alternative: with exactly one player, offline, his own work is the only source, at the own-work rate, and that is enough to reach every song.

#### Scenario: A lone Músico fills it by his own work
- **GIVEN** exactly one offline player, a Músico, with Sabor 0, working at a bench
- **WHEN** 60 s pass
- **THEN** his Sabor is 36

#### Scenario: A teammate's work in reach fills it faster
- **GIVEN** a host Músico with Sabor 0 standing idle and a teammate working at a bench 1 tile away
- **WHEN** 10 s pass
- **THEN** his Sabor is 15; with the teammate working 10 tiles away it would still be 0

#### Scenario: Nobody else carries the meter
- **GIVEN** a Pescador working at a bench
- **WHEN** 10 s pass
- **THEN** their Sabor is 0

### Requirement: The Músico's songs
The three songs SHALL be data rows named after styles (son at 30, guaguancó at 60, bolero at 100), never a real song. When the Músico uses an instrument (the maracas) the host SHALL start the best song his Sabor opens and take that song's threshold from the meter; below 30, or while a song plays, the maracas do only what they do for anyone. While a song lasts (45 s the son, 60 s the others) every living player within 8 tiles of him, himself included, and every rider of the crossing he rides SHALL gain its Ánimo each second (0.2, 0.2, 0.3), the bolero's energy (0.3 a second), and work the bench, build sites and mends at the song's factor (1.25 for the guaguancó and the bolero). Solo alternative: with exactly one player the song's gifts land on the Músico himself.

#### Scenario: Solo, the maracas start the son
- **GIVEN** exactly one offline player, a Músico, with Sabor 36 and Ánimo 40, carrying maracas
- **WHEN** he plays them
- **THEN** the son plays, his Sabor is 6, and 5 s later his Ánimo is above where the maracas left it

#### Scenario: The guaguancó speeds the work
- **GIVEN** a Músico (who works at 0.8) with Sabor 60 and a recipe of 100 s
- **WHEN** he plays, and then works the recipe
- **THEN** it takes him 100 s instead of 125 s while the guaguancó lasts, and 125 s again once it ends

#### Scenario: One song at a time
- **GIVEN** a Músico whose son is playing, with Sabor 100
- **WHEN** he plays the maracas again
- **THEN** no new song starts and his Sabor is still 100
