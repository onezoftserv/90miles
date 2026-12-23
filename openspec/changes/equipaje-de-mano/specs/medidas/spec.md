## ADDED Requirements

### Requirement: Equipaje de mano
With Equipaje de mano each player SHALL have 6 slots where a run has 12, from the first beach to the shore, whoever joins halfway, comes back from the dead or goes on with a kept run among them. It is the exception to the count of "Inventory" (`crafting-inventory`) and of "Inventory strip" (`inventory-hud`). The weight limit, the size of a stack, what a bundle, a cooler or the raft's locker holds SHALL be what they are. Nothing in the game SHALL ask a player for more kinds of things at once than fit in six slots with the tool in one of them.

The first time in a run that a player's prompt says that there is no slot for a thing (not for its weight, nor for a drink taken on the spot), their notice row SHALL say how a bundle is tied, once for each player and kept with the run. The first time it says so with the raft built and no locker on it, the row SHALL say in the same way that one fits.

It goes with every other medida. With exactly 1 player, offline, the same.

#### Scenario: Solo, the first beach
- **GIVEN** one offline player with Equipaje de mano who carries nothing
- **WHEN** they look at the strip
- **THEN** it has six slots in the middle of the bottom band, numbered 1 to 6, and the keys 7 to 12 do nothing

#### Scenario: Solo, one too many
- **GIVEN** the same player with six different things and a seventh on the sand
- **WHEN** they stand by it
- **THEN** the prompt says that it does not fit, and the row how to tie a bundle; the next time only the prompt speaks

#### Scenario: Solo, checked luggage
- **GIVEN** the same player on island 2, the raft built with no locker, and again no slot for a thing
- **WHEN** they stand by it
- **THEN** the row says that the raft has room for a locker and what it takes, once in the run

#### Scenario: Solo, a kept run
- **GIVEN** one offline player who left a run for later wearing gloves and a hat, with ten slots on the strip and all of them full
- **WHEN** they go on with it
- **THEN** they wear both and have the ten things, and nothing lies on the sand

#### Scenario: Four players
- **GIVEN** a host with the medida and a guest whose copy was born with twelve slots
- **WHEN** the guest's screen shows the island
- **THEN** their strip has six, and so has every bag on both screens

### Requirement: What is worn is not luggage
With this medida a thing that is worn SHALL not take a slot from its wearer, and SHALL give one more: for each, the strip has two slots over the six, one that holds it and one to use. The military belt has two pockets of its own and gives those, not one more. No more than eight slots are added in all, and the strip never has more than fourteen; what is put on past that gives what is left, or nothing. It is the exception to "at most four in all" of "Gear that adds slots" (`crafting-inventory`); the rest of that requirement SHALL hold for every garment: taken off, it is refused while what its slots hold does not fit in the rest, and gone in another way, what they hold moves to empty slots or lies at the player's feet; on a crossing it floats beside the deck ("What the sea takes" of `crossing`). Carried and not worn it takes a slot like anything else.

A squall that takes a worn hat ("A squall takes a worn hat") SHALL take its pocket, lay what does not fit at the wearer's feet, and tell of the hat as today; its warning SHALL speak of the pocket. Each garment SHALL say its line the first time it is put on in the run, and its card SHALL say that worn it takes no slot, and how many it gives. Every peer SHALL see the host's count. With exactly 1 player, offline, the same.

#### Scenario: Solo, gloves on the first island
- **GIVEN** one offline player with six different things, the cloth gloves among them
- **WHEN** they put the gloves on
- **THEN** the strip has eight slots, two of them empty, and the row says "Con los guantes puestos te cabe una cosa más. Saluda con la otra mano."

#### Scenario: Solo, the Ex-militar
- **GIVEN** one offline Ex-militar starting a run with the medida
- **WHEN** they look at the strip
- **THEN** it has nine slots, with the belt in one, the machete in another and seven empty

#### Scenario: Solo, off again
- **GIVEN** one offline player wearing gloves with eight slots full
- **WHEN** they try to take them off
- **THEN** it is refused with "Lo que llevas en ese bolsillo no cabe en otro lao.", and nothing has moved

#### Scenario: Solo, the hat goes
- **GIVEN** one offline player wearing a yarey hat, with every slot full, as a squall falls
- **WHEN** it takes the hat
- **THEN** the strip has two fewer; of the two things that were in the last slots one is where the hat was and the other lies at their feet; nothing else has moved, and the player says that the hat has gone

#### Scenario: Solo, dressed for the snow
- **GIVEN** one offline player wearing gloves, a hat, a life vest and fins
- **WHEN** they put on sunglasses too
- **THEN** the strip still has fourteen slots and the sunglasses take one of them

#### Scenario: A client's bag
- **GIVEN** a host and a guest with the medida
- **WHEN** the guest puts on a hat
- **THEN** both screens have that bag with eight slots, and the host's with six
