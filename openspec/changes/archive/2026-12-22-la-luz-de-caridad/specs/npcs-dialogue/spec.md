## ADDED Requirements

### Requirement: Caridad's list
*La lista de Caridad* SHALL be a found text of four handwritten pages, read in order from the inventory like the others: the raft she missed in 1991, the rafts of August 1994, the names on the wall, and a last page that says the lamp in the tower takes one jug and that Octavio's letter is there. She writes standard Spanish without the spoken contractions. Each page fits the sign-note card in both languages. Solo: the lone player reads it alone.

#### Scenario: Solo reads it
- **GIVEN** one offline player carrying the list
- **WHEN** they read it
- **THEN** its four pages open in order and the list stays in the bag

### Requirement: Alfredo at the dark house
Where Alfredo stands at the keeper's house of the dark lighthouse, his greeting SHALL say what he found there: he came too late, he buried her, and she left her list and a letter for a man whose funeral he went to. He then joins as he does elsewhere. On any other island his greeting is unchanged. Solo: one player hears it.

#### Scenario: Solo hears it
- **GIVEN** a 1-player run, offline, on the dark lighthouse, Alfredo not met before
- **WHEN** the player talks to him
- **THEN** he greets with the dark house's lines

### Requirement: The found letter and the captain
When Caridad's letter decides a capture and it was found (`caridad_carta_hallada`), the carrier SHALL answer Rodríguez that the house was dark and the letter was waiting there, in place of saying she gave it, and he takes off his cap before he lets the party go. The favour is otherwise the same: once a run, everything kept. Solo: the lone player answers.

#### Scenario: Solo, the found letter
- **GIVEN** a solo player with no background carrying the letter found on the dark lighthouse, captured for the first time
- **WHEN** the scene plays
- **THEN** after his question the player says the house was dark, he takes off his cap, and he lets the player go on

#### Scenario: The given letter
- **GIVEN** a solo player carrying the letter Caridad gave
- **WHEN** the scene plays
- **THEN** the player answers that she gave it, as before
