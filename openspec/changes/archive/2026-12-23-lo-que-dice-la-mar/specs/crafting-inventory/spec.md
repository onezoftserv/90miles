## MODIFIED Requirements

### Requirement: Light recipes and the raft's lamp
The workbench SHALL list *Chismosa* (1 broken bottle, 1 rag, 15 s: a dry chismosa) and *Mechón* (1 driftwood, 1 rag, 1 dry grass, 10 s: a torch). The raft SHALL take the fitting *Farol* (1 chismosa, 1 rope): a beached raft with it is a light in a lit phase that burns no fuel, and at sea rocks and debris do 0.9 of their damage at any hour and, in a lit phase, the lamp lights the deck and shows them sooner (crossing "The raft's lamp at sea").

#### Scenario: A raft with the farol is lit at night
- **GIVEN** a beached raft whose fittings include the farol
- **WHEN** it is night
- **THEN** a light stands on the raft; without the fitting, or by day, none

### Requirement: A remainder with no room
When the last use of an item leaves a remainder item and the player's inventory cannot take it (no slot, or the weight limit), the host SHALL lay the remainder on the ground where the player stands, as an ordinary pick-up that every player sees and anyone may take. It SHALL NOT be lost without a trace on an island. An item given by a use's effect (the packed kit taken apart, the milordo) SHALL follow the same rule: the units that do not fit lie at the feet of the player who gets them. On a crossing, where nothing can lie on the ground, what does not fit SHALL float beside the deck of the player who gets it for the sea's float time (crossing "What the sea takes"); only a rider of a crossing with no deck loses it. A remainder that fits goes into the inventory as before. With exactly 1 player, offline, the rule is the same.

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

#### Scenario: Solo, an empty can at sea
- **GIVEN** one offline rider on a raft with every slot full
- **WHEN** an item leaves a pot they have no room for
- **THEN** the pot floats astern of the deck, theirs to take back while it floats

### Requirement: The pot
A pot (`caldero`, the remainder of an eaten can) SHALL be set on any lit fire whose roasting sticks hold nothing, a ground fire included, by a player who has it in their hand, with one press and no workbench. While it stands there, a press with an ingredient in hand SHALL put one unit of it in (one use of an item with uses), up to the table's most (3). With at least the table's least (2) in it and either nothing in hand or a full pot, holding interact for the table's cook time (4 s) SHALL cook: the host reads the dish and its units from the cook tags of what went in (`game/resources/caldero.tres`), gives them to the cook (what they cannot carry lies by the fire) and empties the pot, which stays on the fire. With nothing in hand and less than a cook in it, or once the fire is out, a press SHALL give back what is raw in the pot as it went in and then the pot. Over a raft's tin stove that has gone out, a player with something in hand who can light it SHALL be offered that instead (escape-routes "El fogón de lata"). A fire that leaves nothing SHALL leave the pot and what was in it on the ground when it goes out. With any other item in hand the pot SHALL offer nothing, so the fire's own prompts answer. The pot and what is in it are host state every client sees; a client never cooks. One offline player does all of it alone.

#### Scenario: Solo cooks on a reef
- **GIVEN** one offline player on a generated reef with no workbench, standing at a fogatica they lit, carrying the pot, 1 raw crab, 1 raw fish and 1 salt
- **WHEN** they press with the pot in hand, then with the crab, the fish and the salt in hand, and then hold interact 4 s with nothing in hand
- **THEN** nothing is cooked at 3.5 s; at 4 s they carry 2 sancocho salao, the crab, the fish and the salt are gone, and the pot still stands on the fire

#### Scenario: A tool in hand leaves the fire alone
- **GIVEN** a pot with 2 fish in it on a lit fire and a player with a knife in hand
- **WHEN** they look at the fire
- **THEN** the pot offers nothing and the fire's put-out prompt answers

#### Scenario: A fogatica dies under the pot
- **GIVEN** a pot with 1 fish and 1 salt in it on a fogatica
- **WHEN** the fogatica goes out
- **THEN** the pot, the fish and the salt lie on the ground where it stood

#### Scenario: The pot waits for bare sticks
- **GIVEN** one offline player at a lit fire with a raw fish roasting on its sticks, holding the pot
- **WHEN** they look at the fire
- **THEN** the pot offers nothing; once they take the fish off, the pot can be set
