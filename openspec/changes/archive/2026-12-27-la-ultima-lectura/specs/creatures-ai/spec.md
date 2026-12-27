## ADDED Requirements

### Requirement: The crabs in the rain
The line shown as a raid's wave leaves its nest ("The raid is announced") SHALL name only what saves the player under the weather of that moment. Under a weather that puts fires out it names the water and no fire; in one that also hurts whoever is out in it, the hurricane, it says to hit them and sends nobody into the sea; under any other it names the water or a fire. Each of the three has at least three ways. With exactly 1 player, offline, the same.

#### Scenario: Solo, crabs in a squall
- **GIVEN** exactly one player, offline, on an island whose wave stands at the nest while a squall falls
- **WHEN** the wave leaves
- **THEN** the notice row sends them to the water and names no fire to stand by

#### Scenario: Solo, crabs in the hurricane
- **GIVEN** the same player, in the hurricane
- **WHEN** the wave leaves
- **THEN** the notice row tells them to hit the crabs, and sends them neither to the water nor to a fire

#### Scenario: Solo, a dry night
- **GIVEN** the same player under a calm sky
- **WHEN** the wave leaves
- **THEN** the notice row names the water or the fire

## MODIFIED Requirements

### Requirement: The final gull's lines
A perch rider's lines SHALL be said in bubbles over the players' heads. Every peer shows every player's lines over that player, from the creature's state that every peer already has, with no message sent, as the spoken meter lines are:
- the player it lands on, the first time it lands on them, says its rider line;
- the first other living rider in peer order within 7 tiles of the gull says its seen line, 2 s after its first landing, once a gull; alone, nobody says it;
- the player it robs says its theft line, at each theft;
- its rider says its dropping line once it has sat on their head for its dropping time, once a gull; with clean speech on, its clean variant.

A line waits while a screen is over the run or a bubble is already over its speaker, and goes with its gull; a player who cannot speak says nothing. A peer says nothing for what it did not see happen: a peer that first sees the gull already perched, a joiner among them, says no rider, seen or dropping line for that ride, only the thefts that follow. Lines never change the simulation. The shipped galleguito's lines are:
- rider: "Una gaviota se me sentó en la cabeza como si tuviera visa.", which names the bird: nothing else has said yet what landed;
- seen: "No lo espantes. Si un pájaro de costa se monta aquí, es que la costa 'tá cerca.";
- theft: "¡Oye, que eso era mío! ...Bueno. Peaje es peaje.";
- dropping: "¡Me cagó el galleguito! ...Bueno, dicen que es buena suerte.", clean "¡Me ensució el galleguito! ...", after 40 s.

With exactly 1 player, offline, the lone rider says the rider, theft and dropping lines.

#### Scenario: Solo rider, theft and dropping
- **GIVEN** a 1-player final crossing whose player carries 3 coconuts, with the galleguito's dice always taking
- **WHEN** it lands, then 60 s pass
- **THEN** the player said the rider line as it landed, the dropping line 40 s after it landed, and the theft line at 60 s, each once

#### Scenario: Clean speech
- **GIVEN** the same crossing with clean speech on
- **WHEN** the galleguito has sat 40 s on the player's head
- **THEN** the player says the dropping line's clean variant

#### Scenario: Co-op, who says which line
- **GIVEN** a host and a client on a final crossing, side by side, the client carrying the most food
- **WHEN** the galleguito lands on the client's player
- **THEN** on both peers the client's player says the rider line, and 2 s later the host's player says the seen line, each once

#### Scenario: A gull already perched is not told
- **GIVEN** a peer whose watch first sees the galleguito already perched on a player
- **WHEN** the crossing runs on with the gull staying on that player, and it robs them
- **THEN** that peer shows no rider, seen or dropping line for it, and shows the theft line

#### Scenario: The feather holder pays no toll
- **GIVEN** a 1-player final crossing whose player carries the *Pluma de galleguito* and 2 coconuts, with the dice always taking
- **WHEN** 120 s pass with the galleguito perched
- **THEN** nothing was taken and the theft line was never said

#### Scenario: Solo, it is named before anything is said to it
- **GIVEN** a 1-player final crossing
- **WHEN** the galleguito lands on the player's head
- **THEN** the player says that a gull sat down there, and the album's line for its first sighting, which may come then or as it robs them, speaks to the gull and says that it sleeps on land, so land is near
