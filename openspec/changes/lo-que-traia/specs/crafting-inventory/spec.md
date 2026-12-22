## MODIFIED Requirements

### Requirement: Host-authoritative crafting
Pick-ups, item uses, deposits, crafts and putting out fires SHALL be requests a player sends to the host; the host checks the sender's own inventory, reach and the recipe, applies the result and syncs it. A client never changes an inventory, a build site or a fire itself. A solo player is their own host and nothing is sent over a network.

#### Scenario: A client's craft is applied by the host
- GIVEN a host and one client at a workbench holding a recipe's inputs
- WHEN the client asks to craft it
- THEN the host consumes the client's inputs and adds the output, and the client sees the same inventory

#### Scenario: A forged request does nothing
- GIVEN a client that asks to craft without the inputs, or to use a slot it has nothing in, on another player
- WHEN the host receives it
- THEN nothing changes

#### Scenario: A downed player cannot craft, deposit or use items
- GIVEN a downed co-op player holding a recipe's inputs and a rain cup, next to a workbench and a build site
- WHEN the host receives their request to craft, deposit or use an item
- THEN the host refuses it and nothing is consumed, while a teammate within reach can still revive them with a rain cup or a coconut and a knife
- AND a solo player in a last stand, who has no teammate, may drink a reviving cup they carry to stand up, but cannot craft, deposit or use any other item

#### Scenario: Going down during a craft, solo
- GIVEN exactly one offline player half way through a bench craft
- WHEN they fall into a last stand beside the bench (the same for a downed, captive or dead player)
- THEN the craft ends, nothing is consumed and nothing is made

### Requirement: Gear that adds slots
A worn item with an inventory-slots modifier SHALL add that many slots to its wearer's strip, at most four in all, each item id once; carried and not worn it SHALL add none. Taking it off SHALL be refused, with a line that says why, while the stacks in the slots it adds do not fit in the rest. A worn item that leaves the bag another way SHALL move what its slots hold into empty slots and lay the rest at the player's feet, each with the uses and the freshness it had. A sealed bundle with no empty slot SHALL stay carried, and a loose stack that is not worn SHALL be laid in its place; with no such stack, what is inside is laid at the feet with what opening it leaves. Every peer SHALL see the host's slot count. The Ex-militar SHALL start a run wearing the military belt. Solo alternative: none needed.

#### Scenario: Solo, the Ex-militar's fourteen slots
- **GIVEN** exactly one offline player who starts a run as the Ex-militar
- **THEN** the military belt is worn and the strip shows fourteen slots
- **WHEN** every slot is full and they try to take the belt off
- **THEN** it stays on and they read "Lo que llevas en el cinto no cabe en otro lao."
- **WHEN** two slots are emptied and they take it off
- **THEN** the strip shows twelve slots and nothing was lost

#### Scenario: A client sees the pockets
- **GIVEN** a host whose player wears the belt with a stack in slot fourteen
- **WHEN** the inventory is replicated
- **THEN** the client's copy has fourteen slots with that stack in the last

#### Scenario: Handing the belt over with full pockets
- **GIVEN** a host and a client, the host's player wearing the belt with every slot full and a machete of 2 uses in the last
- **WHEN** they hand the belt to the client
- **THEN** the machete lies at their feet with 2 uses, and a rotten crab there would lie rotten

#### Scenario: A jaba in the pocket that goes
- **GIVEN** the same player with a tied jaba in the last slot
- **WHEN** the belt leaves
- **THEN** the jaba is still carried, sealed, and a loose stack lies at their feet instead

#### Scenario: Solo, opening a bundle with the belt worn
- **GIVEN** exactly one offline player wearing the belt and carrying a tied jaba with 3 stacks inside, with room for them
- **WHEN** they open it
- **THEN** all 3 come out
