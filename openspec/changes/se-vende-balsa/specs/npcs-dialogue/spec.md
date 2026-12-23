## ADDED Requirements

### Requirement: The man with the sign
The man who sells a raft that was left SHALL be the seller of `y-la-balsa`, by the same name, looks and voice. He stands with his sign on free dry cells within 12 steps of the island's place for a raft, off its ground, off the ways off, the posts, the people and the finds, with the raft propped on its side beside him; where there is room for him and not for it, he says that it is round the back. He calls out once, when the first living player comes within 5 tiles, with the words for how the raft was left (`lines.md`): with the clerk, with him, or alone. The sign names the first fitting on the raft that the clerk could keep, in the order of `y-la-balsa`'s list. He is spoken to within 3 tiles and has "The seller's panel" of `ui-shell`, with no question: he never doubts whose it is. When the first thing is put in the site, and when the party's own raft is finished, he has a line for it. Sold, he folds his sign and walks off. Ramón SHALL have the raft that was bought back among his news ("Word gets round"). He cannot be hurt, robbed or pushed, and creatures and patrols take no notice of him. With exactly 1 player, offline, the same.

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
