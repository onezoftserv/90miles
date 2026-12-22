## ADDED Requirements

### Requirement: Animals have a picture for their moments
The feral dog, the rat and the iguana SHALL have pictures of their own for a warning and a bite; the moray, the sea snake and the boa for a bite; the dogs, the rat, the hutía, the iguana, the moray, both snakes, the four sharks, both crocodiles, the pelican and the frigatebird for a death: thrown, then lying. A bite SHALL open its jaws on the way out and have them shut on the way back. None of these animations SHALL have more than four different pictures, and none SHALL loop. An animal that runs in to bite SHALL be drawn in one leap for the whole run and SHALL bite once, where the run ends, and never because a blow sent it back. A shark that strikes SHALL be drawn turned to the one it struck, with its mouth on them, for as long as the picture of its strike lasts. No animal SHALL be drawn stretched: a boss is as large as its own sheet. The crocodiles, hidden, SHALL shut their eyes now and then. With exactly 1 player, offline, all of it is the same.

#### Scenario: Solo, a rat
- **GIVEN** one offline player beside a rat
- **WHEN** it warns and bites
- **THEN** its back goes up as the warning fills, it stretches out with its mouth open onto the player, and its teeth are shut as it goes back

#### Scenario: Solo, a dog's spring
- **GIVEN** one offline player and a feral dog that crouches
- **WHEN** it springs and reaches them
- **THEN** it is one leap with its jaws open all the way in, and one bite as it lands

#### Scenario: Solo, a shark's bite
- **GIVEN** one offline player who swims, bleeding, and a shark that circles them
- **WHEN** it strikes and swims away
- **THEN** its open jaws are seen on the player first, and only then does it turn

#### Scenario: Solo, a dog that dies
- **GIVEN** one offline player who kills a feral dog
- **WHEN** the blow lands
- **THEN** the dog is seen thrown with its legs under it, then on its side, and not upside down

#### Scenario: An eye on the water
- **GIVEN** a crocodile in hiding
- **WHEN** three seconds pass
- **THEN** its eyes shut once and open again

### Requirement: A dive has its four pictures
The pelican and the frigatebird SHALL dive in four pictures: they fold, fall with the wings shut, take the thing with the head down, and come up with the wings open. The one with the head down SHALL show only over water; over sand or a deck the fall SHALL be held in its place.

#### Scenario: Solo, over the water and over the sand
- **GIVEN** one offline player and a pelican that dives, once over the water and once over the beach
- **WHEN** it reaches the bottom of its dive
- **THEN** over the water its tail and its feet stand out of the splash, and over the beach no part of it goes into the sand
