## ADDED Requirements

### Requirement: The two who fish and the man who looks for his dog
*La de la vara* and *El de la carnada* SHALL be a woman and a man of the other balseros' people, drawn by the run's number from the looks its mates come from and who are not among its mates in that run; when all the women are, she is one of them and that island's camp stands without her. What they call SHALL follow what the party did to that group in the run: the same words back for whoever robbed it, whatever else they did, the good news for whoever helped, and otherwise the first or the second meeting by each player's own book. They say why no patrol looks at them the first time one is in sight, and what they have caught half way. *El que busca al perro* SHALL come from a free cell 10 to 16 steps away, the farthest from any player, push, and leave; with a dog that follows somebody of the party he says that it is not his. None of the three asks for anything, trades, joins, stays or can be hurt; they have a name, a voice and their lines (`lines.md`) and no memory across runs of their own but the card's. With exactly 1 player, offline, the same.

#### Scenario: Solo, helped before
- **GIVEN** one offline player who brought the other balseros their two ropes on island 2, and lands on island 3 with the loan
- **WHEN** the two call out
- **THEN** they say "¡Eres tú! ¡Tu balsa 'tá aquí! ¡El más grande es pa' ti, en cuanto pique!", and 156 s after the landing 3 salted fish lie by the raft

#### Scenario: Solo, robbed before
- **GIVEN** one offline player who robbed the other balseros in this run
- **WHEN** the two bring the raft in by themselves
- **THEN** they say "Aquí 'tá. Pescao no te dejamos: tú te sirves sin que te brinden.", and leave none

#### Scenario: Solo, the camp is on that beach
- **GIVEN** an island with the other balseros' camp and the raft out fishing
- **WHEN** the player walks from one to the other
- **THEN** nobody is seen in both places

## MODIFIED Requirements

### Requirement: Ramón heard about the raft
Ramón SHALL have the raft among his news ("Word gets round"), with one line for each of three doors of the clerk and the seller (`lines.md` of `y-la-balsa`): the three stamps, the cut chain and the full price paid; and one line for each of the other three cards, whatever the door (`lines.md`). A raft left behind has none. With exactly 1 player, offline, the same.

#### Scenario: Solo, more legal than his boat
- **GIVEN** one offline player on island 3 who has met Ramón and then got the three stamps
- **WHEN** they talk to him again
- **THEN** he says "¿Con tres cuños? Entonces esa balsa 'tá más legal que mi bote.", and not a second time in that run

#### Scenario: Solo, an octopus
- **GIVEN** one offline player who finished the booby's nest on island 3 and has met Ramón
- **WHEN** they talk to him again
- **THEN** he says "¿Una boba en la balsa? En mi bote hubo un pulpo. Ese sí ayudaba: ocho manos.", and not a second time in that run

### Requirement: The man with the sign
The man who sells a raft that was left SHALL be the seller of `y-la-balsa`, by the same name, looks and voice. He stands with his sign on free dry cells within 12 steps of the island's place for a raft, off its ground, off the ways off, the posts, the people and the finds, with the raft propped on its side beside him; where there is room for him and not for it, he says that it is round the back. He calls out once, when the first living player comes within 5 tiles, with the words for how the raft was left (`lines.md`): with the clerk, with him, with the two who fish, with the bird, up in the bushes, or alone. The sign names the first fitting on the raft that the clerk could keep, in the order of `y-la-balsa`'s list. He is spoken to within 3 tiles and has "The seller's panel" of `ui-shell`, with no question: he never doubts whose it is. When the first thing is put in the site, and when the party's own raft is finished, he has a line for it. Sold, he folds his sign and walks off. Ramón SHALL have the raft that was bought back among his news ("Word gets round"). He cannot be hurt, robbed or pushed, and creatures and patrols take no notice of him. With exactly 1 player, offline, the same.

#### Scenario: Solo, left with the clerk
- **GIVEN** one offline player who left in the rowboat while the clerk had the raft
- **WHEN** they come within 5 tiles of the man
- **THEN** he calls "¡Balsa con papeles! ¡Tres ventanillas ha pasado! La cadena va de regalo."

#### Scenario: Solo, an empty locker
- **GIVEN** one offline player whose raft was left with a locker full of food
- **WHEN** they buy it back
- **THEN** the locker is on it, empty, and he swears that he found it that way

#### Scenario: No room for two
- **GIVEN** a last bar with a free cell for him and none for the raft on its side
- **WHEN** a player talks to him
- **THEN** he says that it is round the back, and it can be bought as anywhere else

#### Scenario: Solo, left with the booby
- **GIVEN** one offline player who left in the rowboat while the booby was on the raft
- **WHEN** they come within 5 tiles of the man
- **THEN** he calls "¡Balsa con experiencia en huevos! ¡Y el huevo 'tá perdío, tú lo sabes!", and there is no egg on it
