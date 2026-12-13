# Spec Delta

## ADDED Requirements

### Requirement: Gear that adds slots
A worn item with an inventory-slots modifier SHALL add that many slots to its wearer's strip, at most four in all, each item id once; carried and not worn it SHALL add none. Taking it off SHALL be refused, with a line that says why, while the stacks in the slots it adds do not fit in the rest. A worn item that leaves the bag another way SHALL move what its slots hold into empty slots and lay the rest at the player's feet. Every peer SHALL see the host's slot count. The Ex-militar SHALL start a run wearing the military belt. Solo alternative: none needed.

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
