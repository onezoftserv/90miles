## MODIFIED Requirements

### Requirement: La familia de Bahamas
Rosita (`npcs/rosita.tres`), the grandmother of a Cuban family that stayed on the storm key, SHALL stand at the door of the family's house on every storm key and talk with a handwritten talk (`dialogue/rosita_talk.tres`), Spanish first in the Cuban voice with the English kept for the slang: while the hurricane is warned she warns it is coming, says where to shelter (her house or a hole dug in the dune) and to tie the raft down, and asks for a hand tying the family's boat down, since her husband will take the party off the key in it once the storm has passed; while it blows she calls the party in; after it, she talks of the family and of the key, and of the boat: ready for them when it was tied, gone with the storm when it was not. No trade; no real people. She shelters in her house and takes no harm from the storm. With exactly 1 player, offline, the lone player hears her the same way.

#### Scenario: Solo hears the warning
- **GIVEN** one offline player who has just landed on the storm key
- **WHEN** they talk to Rosita before the hurricane comes in
- **THEN** her lines say the storm is coming, where to shelter and to tie the raft down

#### Scenario: Her lines read right
- **GIVEN** Rosita's talk
- **WHEN** its lines are checked
- **THEN** every line has Spanish and English text, holds no digits, fits four rows, and the Spanish uses the spoken contractions

#### Scenario: Solo hears of the boat after the storm
- **GIVEN** one offline player on the storm key who tied the family's boat down before the hurricane
- **WHEN** they talk to Rosita after the hurricane has passed, until she has said each of her lines once
- **THEN** one of her lines says her husband will take them to the last bar in the boat; had the boat been lost, one would say the storm took it
