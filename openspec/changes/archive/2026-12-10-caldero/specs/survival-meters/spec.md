# Spec Delta

## ADDED Requirements

### Requirement: A fire at midday
Between 10:00 and 16:00 a lit fire SHALL add Calor to every living player within the table's distance of it (2 tiles) at the table's rate (1 per second; `game/resources/caldero.tres`), in shade or out of it, on top of the sun's own rise. Outside those hours, beyond that distance, or once the fire is out it adds nothing. The host applies it; a lone player is warmed by the same rule.

#### Scenario: Solo cooks at noon
- **GIVEN** one offline player with Calor 20 standing 1.9 tiles from a lit fire at midday
- **WHEN** 10 s pass
- **THEN** the fire has added 10 Calor; at 2.1 tiles, after 16:00, or with the fire out, it adds none
