## ADDED Requirements

### Requirement: The light on every peer
Every peer SHALL work out the three places from the run's number and when they show from the plan and the clock. Which one has the mark, and whether it is settled, SHALL go with the crossing's play state ("Crossing play state on every peer") as one number, on change and with each resync. With it every peer puts the mark under the same light, drifts the vessel to the same lane, puts out the same two lights and calls the reef from the same lanes, a joiner and a rider who comes back included. No beat of the plan changes. A vessel whose party has a place already reads it from the run's flag. Whether a light is called by its name or by its hint is each player's own. With exactly 1 player, offline, nothing is sent.

#### Scenario: Two against one
- **GIVEN** a host and two clients on one raft, the clients paddling east and the host west
- **WHEN** the choice is settled with the raft 3 tiles east
- **THEN** all three peers show the right-hand light alone, see the reef's rocks around lane 4 and read the same ending

#### Scenario: Back just in time
- **GIVEN** a client who dropped before the coast came up and comes back after the choice was settled
- **WHEN** they have the crossing again
- **THEN** they see the one light the others see and the rocks come on the same lanes

#### Scenario: Two names for one light
- **GIVEN** a host who has landed at the marina and a client who has not, with the marina ahead
- **WHEN** the coast comes up
- **THEN** the host reads "la marina" and the client the masts, and both land there

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** they choose a light
- **THEN** nothing is sent to anyone

## MODIFIED Requirements

### Requirement: The same place on every peer
The host SHALL set the run flag `donde:<place>:<scene>` once a run, when the first vessel on the last crossing settles its light with somebody aboard or swimming beside it alive (`crossing`, "Three lights on the coast"), or, for a vessel with no lights to choose, when its crossing ends without the cutter's ram and with somebody of it alive, before its result is sent. The first to do either decides, whichever raft comes later. The scene, 1 or 2, comes from the host's own count of that place, since each profile has another. So every peer that reads the ending ("Every peer reads the same ending") reads the same three pages, each in its own language, over the same picture; whoever joined or came back on that crossing too, because the flags reach them whole. A peer that does not know the place it is told SHALL read the ending with no place. The flag is not kept with a run that is put down. With exactly 1 player nothing is sent.

#### Scenario: Two languages, one lawn
- **GIVEN** a host in Spanish and a client in English whose raft touches land
- **WHEN** the summaries show
- **THEN** both stand on the golf course, the host reads "¿Y lo demás de qué color es?" and the client "And what color's the rest of it?"

#### Scenario: Two rafts
- **GIVEN** a party of three whose first two settle on the marina on one raft while the third is still at sea on another
- **WHEN** the third lands, before them or after, and the ending plays
- **THEN** all three read the marina

#### Scenario: A raft that brings nobody
- **GIVEN** a party of three on two rafts, whose first raft comes to the coast with its two riders dead
- **WHEN** the third's raft settles on a light, later
- **THEN** that is the run's place

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** they land
- **THEN** the flag is set the same way and nothing goes out
