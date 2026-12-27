## ADDED Requirements

### Requirement: A beached raft is a refuge
A beached raft SHALL shelter a player who stands anywhere on her as she is drawn (six tiles by three, on the side and as far up the beach as she lies, her back edge included), or within 1.25 tiles of the cell she sails from. No raid crab, land crab or feral dog SHALL come onto that ground, and none of them SHALL bite, pinch or rob a player who stands there, nor take food that lies there. One that stood there as she was finished, or that the tide put there, SHALL walk off her before anything else, whoever is aboard, and a land crab dry-shod; with no way off, it goes on as it is and still reaches nobody aboard. Only a finished raft of the party's own is a refuge: one still being built shelters nobody, nor does another crew's. The dominoes night's feast still takes all that was left uncovered, and the ship's rats go where they went. The host decides, as before. The same with exactly 1 player, offline.

#### Scenario: Solo, a night at the far end
- **GIVEN** exactly 1 offline player with 2 coconuts, standing on a beached raft at the end farthest from the cell she sails from, at night, with a released raid crab
- **WHEN** 60 s pass
- **THEN** the player has 100 health and 2 coconuts, and no crab has come onto the raft

#### Scenario: Solo, the crabs of the beach
- **GIVEN** exactly 1 offline player standing there, and five land crabs on the sand round the raft
- **WHEN** 60 s pass
- **THEN** the player has lost no health; back on the sand, a crab beside them pinches

#### Scenario: Solo, finished over a crab
- **GIVEN** a raid crab on the sand where a raft is finished
- **WHEN** 8 s pass
- **THEN** it stands off the raft; and the same with the player aboard and food in the bag, whom it neither follows on her deck nor harms

#### Scenario: Solo, on her back edge
- **GIVEN** exactly 1 offline player with 2 coconuts standing on the planks drawn behind her cells, a land crab and a released raid crab on the sand behind her
- **WHEN** 60 s pass
- **THEN** the player has 100 health and 2 coconuts

### Requirement: Land crabs keep to ground they can use
Land crabs SHALL come out only on cells they may stand on as the ground is at that moment: under a king tide, on the sand the sea has left, and never under a beached raft. A land crab that finds no way to a piece of food (water, or a raft with no way round her, between them) SHALL let it be for 20 s and go for the next, or wander; after that it looks again, so food behind a ford is taken once the ford is dry. Only a search for that food tells it so, not one it made to get somewhere else. The same with exactly 1 player, offline.

#### Scenario: Solo, a king tide's night
- **GIVEN** exactly 1 offline player on the crescent sandbar, on a run with the king tide, as night falls
- **WHEN** the land crabs come out
- **THEN** none of them stands in the water

#### Scenario: Solo, food across a channel
- **GIVEN** exactly 1 offline player, a land crab, a coconut across a band of shallows from it, and another farther off on its own side
- **WHEN** 90 s pass
- **THEN** it has taken the one on its side; and once the shallows are dry it takes the other

## MODIFIED Requirements

### Requirement: Raid counters
A lone player SHALL have these counters, each working without a teammate. A raid crab never enters water, and a player standing in water (shallows included) is never bitten or robbed by one. A raid crab never comes onto a beached raft ("A beached raft is a refuge"), and a player standing on her is never bitten or robbed. A raid crab never enters the light of a lit fire (5 tiles), leaves it at once if a fire is lit around it, and never bites or robs a player inside it; the fire shows to patrols as before. A player who carries no food and is more than 8 tiles from every raid crab is not approached; food that was eaten cannot be taken. A raid crab is slower than a walking player and a player who keeps walking is not bitten. A fire needs a workbench as before, so on islands without one the counters are the water, the raft, the food and the walk.

#### Scenario: Solo in the shallows
- **GIVEN** a 1-player island at ramp stage 4, the player carrying 2 coconuts
- **WHEN** the player stands in the shallows from the warning until the raid is over
- **THEN** the player has 100 health and 2 coconuts, and no raid crab ever stood in water

#### Scenario: Solo on the beached raft
- **GIVEN** a 1-player night, the player carrying food and standing on a beached raft, at any place of her, and a released raid crab
- **WHEN** 60 s pass
- **THEN** the player is unhurt, keeps the food, and the crab never came onto the raft

#### Scenario: Solo by a lit fire
- **GIVEN** a 1-player night, the player carrying food 2 tiles from a lit fire, and a released raid crab
- **WHEN** 60 s pass
- **THEN** the player is unhurt, keeps the food, and the crab never came within 5 tiles of the fire

#### Scenario: Solo food eaten draws nothing
- **GIVEN** a 1-player night, the player carrying no food 25 tiles from a released raid crab
- **WHEN** 40 s pass, then the player picks up a coconut and 40 s more pass
- **THEN** the crab stayed more than 8 tiles away and the player was unhurt at the first moment; at the second the player has 97 health and no coconut

#### Scenario: Solo walking away
- **GIVEN** a 1-player night, the player carrying food 3 tiles from a released raid crab
- **WHEN** the player walks away at 4 tiles a second for 5 s
- **THEN** the player is unhurt and keeps the food

### Requirement: Shelter from the pack
A feral dog SHALL never step into water, into a lit fire's or a holding lamp's light, or onto a beached raft ("A beached raft is a refuge"), and leaves a light lit round it. A hunted player who stands in one of these ends the hunt: the dogs show the give-up tell, go to their dens and rest 30 s before they hunt again. A downed, captive or taken player is never hunted or bitten. Solo: a player in their last stand is left alone the same way.

#### Scenario: Solo, into the shallows
- **GIVEN** a night, one offline player hunted by three feral dogs 3 tiles from the shallows
- **WHEN** the player walks into the shallows and stays
- **THEN** within 2 s every hunter is in GIVE_UP or walking home, none entered the water, and the player is not bitten while they stay

#### Scenario: Solo, by a fire
- **GIVEN** a night and one offline player 2 tiles from a lit fire, with three feral dogs prowling 8 tiles away
- **WHEN** 60 s pass
- **THEN** no dog came within the fire's light and the player was not bitten

#### Scenario: Solo, downed
- **GIVEN** a night and one offline player who goes down while three feral dogs hunt them
- **WHEN** 20 s pass
- **THEN** no dog bites them again

#### Scenario: Solo, at the raft's far end
- **GIVEN** a night, one offline player with a raw fish standing on a beached raft at the end farthest from the cell she sails from, and a feral dog that hunts them
- **WHEN** 60 s pass
- **THEN** no dog came onto the raft, and the player is unhurt and keeps the fish

### Requirement: Meat draws the pack
A feral dog SHALL take meat (the MEAT tag) instead of a bite: a darting dog takes one unit of meat the player has in hand, a player within 1.5 tiles can hand it one, and a prowling dog fetches meat lying within its sight (by day within 5 tiles of its den), but not from a beached raft. It eats where it took it for 45 s; uncowed dogs within 12 tiles drop their hunt and lie round it. Solo: a lone player's meat works alike.

#### Scenario: Solo, the fish in hand
- **GIVEN** a night, one offline player with a raw fish in hand hunted by three feral dogs
- **WHEN** the next dog darts in
- **THEN** the player loses one raw fish and no health, that dog lies down eating, the other hunters walk over and lie round it, and none bites anyone for 45 s

#### Scenario: Solo, a stash in the dark
- **GIVEN** a night, a pick-up of 2 raw fish on the ground 6 tiles from a prowling feral dog and no fire
- **WHEN** 20 s pass
- **THEN** the pick-up holds 1 raw fish and the dog lies by it in FEAST

#### Scenario: Not meat
- **GIVEN** a night, one offline player with a coconut in hand hunted by a feral dog
- **WHEN** the dog darts in
- **THEN** it bites them and the coconut stays

### Requirement: Raid crabs go round what they may not enter
A raid crab SHALL plan its way round beached rafts, lit fires and the lights that hold it, out and home. With no way round it goes up to the edge and holds there. A crab going home that has not moved for 8 s SHALL dig itself in and leave the island where it stands, with what it carries, so that a raid always ends. Land crabs and feral dogs SHALL plan their way round beached rafts too. The rule holds for exactly 1 player.

#### Scenario: Solo raft on the way home
- **GIVEN** a 1-player night, a beached raft on the straight way between a released raid crab and its nest
- **WHEN** the crab marches on the player and is then called home
- **THEN** it reaches the player and later its nest, and never came onto the raft

#### Scenario: Solo no way home
- **GIVEN** a 1-player night, a raid crab called home whose nest lies inside a lit fire's light
- **WHEN** it has stood still for 8 s
- **THEN** it leaves the island there and never entered the light

#### Scenario: Solo, the food behind the raft
- **GIVEN** a 1-player night, a land crab, and food on the ground with a beached raft on the straight way to it and open sand round her
- **WHEN** 90 s pass
- **THEN** the food was taken, and the crab never came onto the raft

### Requirement: Land crabs keep out of the water
A land crab SHALL NOT step into water of any kind, shallows included, whatever it is doing, and SHALL leave food that lies there. It SHALL NOT pinch a player who stands in the water, however near. One the tide catches is put on the nearest dry ground, as any stranded creature is ("Navigation follows the tide"); one that stands in the water for any other reason SHALL walk to the nearest dry ground within 8 tiles before anything but fleeing a light. The ship's rats are not held by this. The same with exactly 1 player, offline.

#### Scenario: Solo, into the water
- **GIVEN** exactly 1 offline player ankle-deep in the first cell of water, and three land crabs on the sand beside them
- **WHEN** 30 s pass
- **THEN** the player has lost no health, and no crab has set foot in the water

#### Scenario: Solo, the tide comes in
- **GIVEN** a land crab on sand that the tide covers
- **WHEN** 3 s pass
- **THEN** it stands on dry sand

#### Scenario: Solo, one that stands in the water
- **GIVEN** a land crab standing in the shallows with dry sand within 8 tiles
- **WHEN** 3 s pass
- **THEN** it stands on dry sand
