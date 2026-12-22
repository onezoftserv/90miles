## MODIFIED Requirements

### Requirement: A remainder with no room
When the last use of an item leaves a remainder item and the player's inventory cannot take it (no slot, or the weight limit), the host SHALL lay the remainder on the ground where the player stands, as an ordinary pick-up that every player sees and anyone may take. It SHALL NOT be lost without a trace on an island. An item given by a use's effect (the packed kit taken apart, the milordo) SHALL follow the same rule: the units that do not fit lie at the feet of the player who gets them. On a crossing, where nothing can lie on the ground, what does not fit is lost. A remainder that fits goes into the inventory as before. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, an empty can and a full bag
- **GIVEN** one offline player on an island with two canned foods in one slot and every other slot full
- **WHEN** they finish one can
- **THEN** one can is left in its slot, and a pot lies on the ground where they stand

#### Scenario: Room in the bag
- **GIVEN** a player with one canned food and empty slots
- **WHEN** they finish the can
- **THEN** the pot is in their inventory and nothing is laid on the ground

#### Scenario: Solo takes a kit apart with a full bag
- **GIVEN** one offline player on an island with a packed rain catcher and every other slot full
- **WHEN** they take it apart
- **THEN** the tarp and both sticks are in their bag or on the ground where they stand

### Requirement: Salting
The salt item SHALL have one use per raw catch it salts (fish, lobster, crab): with that catch carried, a 4 s use takes one unit of it and one salt and gives one salted catch (`pescado_salao`), which never spoils. Only a catch that is not podrido is salted: the sound stack is the one taken when both are carried. With none of them carried the use is refused; with only podrido catch carried the refusal says salt does not save it. The Pescador's craft (*Salar la pesca*) SHALL take the same three raw catches (the `CATCH` tag), never cooked food, a pot or land meat. No recipe that asks for an input by tag takes podrido food. It needs no bench and no fire. Solo: one offline player salts alone.

#### Scenario: Solo salts a lobster on a reef
- **GIVEN** one offline player on a reef carrying 2 salt and 1 lobster
- **WHEN** they use the salt
- **THEN** they carry 1 salt, no lobster and 1 salted catch, which is still fresh 5000 s later

#### Scenario: Solo carries only a rotten fish
- **GIVEN** one offline Pescador carrying salt and 1 podrido raw fish
- **WHEN** they use the salt, or open *Salar la pesca*
- **THEN** both are refused and the fish is still podrido in the bag

#### Scenario: The pot is not the catch
- **GIVEN** one offline Pescador carrying a sancocho in the first slot and a sound raw fish in the second
- **WHEN** they craft *Salar la pesca*
- **THEN** the raw fish becomes a salted catch and the sancocho is untouched
