## MODIFIED Requirements

### Requirement: La familia de Bahamas
Rosita (`npcs/rosita.tres`), the grandmother of a Cuban family that stayed on the storm key, SHALL stand at the door of the family's house on every storm key and talk with a handwritten talk (`dialogue/rosita_talk.tres`), Spanish first in the Cuban voice with the English kept for the slang: while the hurricane is warned she warns it is coming, says where to shelter (her house or a hole dug in the dune), asks whether there is a raft and says where a loose one is tied, and asks for a hand tying the family's boat down, since her husband will take the party off the key in it once the storm has passed; while it blows she calls the party in; after it, she talks of the family and of the key, and of the boat: ready for them when it was tied, gone with the storm when it was not. No trade; no real people. She shelters in her house and takes no harm from the storm. With exactly 1 player, offline, the lone player hears her the same way.

#### Scenario: Solo hears the warning
- **GIVEN** one offline player who has just landed on the storm key
- **WHEN** they talk to Rosita before the hurricane comes in
- **THEN** her lines say the storm is coming, where to shelter and, if there is a raft and it is loose, where to tie it

#### Scenario: Her lines read right
- **GIVEN** Rosita's talk
- **WHEN** its lines are checked
- **THEN** every line has Spanish and English text, holds no digits, fits four rows, and the Spanish uses the spoken contractions

#### Scenario: Solo hears of the boat after the storm
- **GIVEN** one offline player on the storm key who tied the family's boat down before the hurricane
- **WHEN** they talk to Rosita after the hurricane has passed, until she has said each of her lines once
- **THEN** one of her lines says her husband will take them to the last bar in the boat; had the boat been lost, one would say the storm took it

## ADDED Requirements

### Requirement: Nobody is told to tie a raft that is not there
What a person says of the hurricane that is coming SHALL be true whether or not there is a raft on the beach, and whether or not it is tied: it asks for the raft before it says where to tie one, or speaks of whatever the listener has. What a companion says of a raft that broke on the crossing SHALL hold before and after the next one is built. The same with exactly 1 player, offline.

#### Scenario: Solo, a storm key reached without a raft
- **GIVEN** exactly one player, offline, on the storm key before the hurricane, with no raft on its beach
- **WHEN** they talk to Rosita twice
- **THEN** no line of hers says that they have a raft

#### Scenario: Solo, the next raft built already
- **GIVEN** exactly one player, offline, whose raft broke on the crossing and who has built another
- **WHEN** Ramón, who sails with them, speaks of the broken one
- **THEN** he does not tell them to build one

### Requirement: Ramón's first page holds with the photo in hand
The page that the libreta writes after a first talk with Ramón by his traps SHALL say only what holds whichever of his greetings there was heard: who he is, the traps he minds there, and a blue raft that weighs on him. The same with exactly 1 player, offline.

#### Scenario: Solo, met with the photo in hand
- **GIVEN** exactly one player, offline, who first talks to Ramón with his son's photo in the bag
- **WHEN** the libreta writes its page on him
- **THEN** the page names Ramón and a blue raft, and does not say that he asked about it, how long ago the boy left or what the sea answers him
