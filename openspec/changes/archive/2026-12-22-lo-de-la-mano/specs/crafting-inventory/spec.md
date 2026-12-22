## ADDED Requirements

### Requirement: What is used leaves the hand
Using up an item SHALL take the unit from the stack used, never from another stack of the same item. Paying a trader, an informer or an inspector SHALL take from the stack in hand first and only then from other stacks of that item.

#### Scenario: Solo eats the rotten one
- **GIVEN** one offline player with two fresh cooked fish in one slot and a rotten one in another
- **WHEN** they eat the rotten one
- **THEN** the two fresh ones are left

### Requirement: A craft with no room
When a finished craft's output does not fit the inventory on an island, the host SHALL lay what does not fit on the ground where the player stands, and the inputs are spent. Off the island nothing is crafted and nothing is spent.

#### Scenario: Solo, a rope and a full bag
- **GIVEN** one offline player with every slot full after the inputs are spent
- **WHEN** they finish twisting a rope
- **THEN** the rope lies where they stand

### Requirement: What a fire or a trap gives back
Raw food in a pot or on the roasting sticks when their fire goes for good, and bait taken back from a trap, SHALL come back with the freshness it had, and an item with uses SHALL come back with the one use it gave.

#### Scenario: Solo, a dying fogatica
- **GIVEN** one offline player whose pot holds a rotten raw fish and a swig of rum
- **WHEN** the fogatica dies
- **THEN** the fish on the ground is still rotten and the rum has one swig

## MODIFIED Requirements

### Requirement: The line in hand
While an item that line-fishes is the item in a player's hand deep water lies within 2 tiles of where they stand, and they stand still on land or in the shallows (not swimming, and not walking unless interact is already held), interact SHALL offer a cast of the line: an 8 s hold after which, on half the holds, the host adds one raw fish and takes one use of it; a hold with no fish costs nothing. It is offered only to that player, only while they can act, and only when nothing else is in reach; letting go early does nothing. A fish that does not fit is lost. Solo: one offline player fishes alone.

#### Scenario: Solo fishes from the shore
- **GIVEN** one offline player on a cell with deep water within 2 tiles and a fishing line (25 uses) in hand
- **WHEN** they hold interact 8 s and the dice bring a fish
- **THEN** they carry one raw fish and the line has 24 uses

#### Scenario: No bite costs nothing
- **GIVEN** the same player
- **WHEN** they hold interact 8 s and the dice bring nothing
- **THEN** the line keeps its uses and they carry no fish

#### Scenario: Far from deep water the line does nothing
- **GIVEN** one offline player inland, with no deep water within 2 tiles, and a line in hand
- **WHEN** they press interact
- **THEN** no cast is offered

#### Scenario: Solo walks the shore with the line in hand
- **GIVEN** one offline player in the shallows by deep water with the line in hand
- **WHEN** they walk, or swim out over the deep
- **THEN** no cast is offered; standing still in the shallows offers it again

### Requirement: An unknown plant hides what it is
While its party does not know it, an unknown plant SHALL show only its look: the look's name and icon wherever a player sees the item (on the ground, in the bag, on its card, on the item line, flying into a player's hands, in a bundle's, locker's or pit's list, as the item offered to a trader, and in a trap's prompt). Its card SHALL show its name, weight, each use's verb with "¿?" for what it does, and the unknown note, and nothing else: no effect, capability, tool verb, fuel, keeping time, touch, recipe or note. Its use SHALL never be refused for changing nothing. What a trader sells and a recipe still name it.

#### Scenario: A fruit at full meters
- **GIVEN** one player at full hunger, thirst and health holding an unidentified jagüey fig
- **WHEN** they use it
- **THEN** the use goes ahead and the jagüey is identified

#### Scenario: The card tells nothing
- **GIVEN** one player holding an unidentified manchineel
- **WHEN** its card is built
- **THEN** its title is "Fruta verde" and no row names health, thirst, poison or its notes

#### Scenario: Solo offers a trader an unknown fruit
- **GIVEN** one offline player holding an unidentified manchineel
- **WHEN** the trade window opens
- **THEN** no row says "Manzanillo"
