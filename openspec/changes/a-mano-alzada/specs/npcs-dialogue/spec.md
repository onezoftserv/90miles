## ADDED Requirements

### Requirement: The minutes
When a vote opens, closes or is cut by somebody who leaves ("A show of hands at the arrow" of `journey`), El amarillo SHALL say over his head, for every player on the island wherever they are, the one line that `lines.md` has for it: a tie that the arrow decides; a tie that goes to who lost before; with hands on both sides, the first way for the first such vote of the run and then the two in turns; everybody's hand for the same; none against with somebody's never raised. The numbers are words, in each peer's language. Right after, every notice row SHALL name the heading decided with its small print, as a turn of one's own does ("Rumbo: …"), whether the arrow moved or not; and the first time in the run that a player loses a vote their row SHALL then say that they are authorized to paddle in disagreement.

In a run of one player he SHALL say the minutes of one over the first turn beside him in the run, and that the one who lost the other time wins over the second. With exactly 1 player, offline, only those two are ever said.

#### Scenario: Solo, the minutes of one
- **GIVEN** one offline player beside El amarillo
- **WHEN** they turn the arrow three times
- **THEN** he says "Un voto a favor. Uno en contra, de la misma persona, pero con disciplina." the first time, "Empate. Gana quien perdió la otra vez. Se aprueba por unanimidad." the second, and nothing the third

#### Scenario: The one who lost
- **GIVEN** a party of three whose vote closes two to one
- **WHEN** he has read the minutes
- **THEN** the three rows say the heading, and then only the third player's says "Perdió la votación. Se le autoriza a remar en desacuerdo."

#### Scenario: Two who disagree
- **GIVEN** a party of two in its first vote, a hand on each side
- **WHEN** it closes
- **THEN** he says "Empate. Manda la flecha, que no se cansa. Se aprueba por unanimidad."

#### Scenario: One hand, and two in their pockets
- **GIVEN** a party of three where one raises a hand and two never do
- **WHEN** the vote closes
- **THEN** he says "A favor, uno. El resto, de acuerdo sin saberlo. Se aprueba."
