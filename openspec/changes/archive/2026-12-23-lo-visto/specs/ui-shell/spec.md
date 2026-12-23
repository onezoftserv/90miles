## ADDED Requirements

### Requirement: The page of what has been seen
The Recuerdos page SHALL have a third side, "Lo visto", behind a button of its own, with two lists: the journey's cays, each variant apart, and the ways off a cay, each heading with how many of how many. A row seen SHALL show its name; one not seen SHALL read "¿?", a cay with its first mile, paler and still able to take the focus. Beside the lists the focused row SHALL say what it is and how many times, or where to look for it, and never the name of what was not seen. The page SHALL open on its first heading with the focus on the first row not seen. It works with keys, pad and mouse, the same with exactly 1 player, offline.

#### Scenario: Solo, first look
- **GIVEN** exactly one player offline who has only stood on the sandbar and left by raft
- **WHEN** they press "Lo visto"
- **THEN** the first list reads "Cayos: 1 de 18" with *El banco de arena* by name and the rest as "¿? · milla N", the second "Maneras de salir: 1 de 15", and the focus is on the first "¿?"

#### Scenario: All of it
- **GIVEN** a profile that has seen every cay and every way off
- **WHEN** the page opens
- **THEN** no row reads "¿?" and the note is "Ya lo viste todo. Ahora te toca contarlo."
