# Spec Delta

## ADDED Requirements

### Requirement: Apuntes
While this peer's own player is in play, on their feet, and either standing still or moving crouched or crawling, a creature within sight (9 tiles; 18 for the patrol boat) that is not on to anyone SHALL count as watched: its synced brain state is none of its note's aware or away states, a kind that stirs is calm, and for the patrol boat and its soldiers the player's own open eye is shut. A thin line SHALL fill over a watched creature. After 10 unbroken seconds of watching a kind, its handwritten entry (one per creature kind, Spanish and English) SHALL be written in this peer's libreta as one more line, shown as any line is, once per kind a run; a frame in which the kind is not watched starts its count again. Notes last the run and are never sent to another peer. A note SHALL be "in use" when written while fewer than 3 are; the libreta page SHALL list every note under the lines with what it gives and a mark while in use, and a press SHALL put it in use or take it out, a fourth taking the place of the one longest in use. With exactly one player, offline, all of this is the same.

#### Scenario: Solo, ten seconds of watching a crab
- **GIVEN** exactly one offline player standing still 3 tiles from a crab that wanders
- **WHEN** 10 s pass
- **THEN** the libreta holds the crab's entry ("El cangrejo de noche primero mira lo que tú cargas…"), the note is in use, and further watching writes nothing more

#### Scenario: A break starts the count again
- **GIVEN** a player who has watched a crab for 6 s
- **WHEN** they walk upright for a moment, then stand still again for 6 s
- **THEN** nothing is written yet; 4 s later it is

#### Scenario: The patrol with the eye open
- **GIVEN** a player standing still 3 tiles from a border guard, with their open eye showing
- **WHEN** 10 s pass
- **THEN** nothing is written; with the eye shut for 10 s the guard's entry is

#### Scenario: The page chooses which three
- **GIVEN** a player with four notes, the first three in use
- **WHEN** they press the fourth on the libreta page
- **THEN** it is in use and the first is not, and the heading reads "Apuntes · 3 de 3 en uso"
