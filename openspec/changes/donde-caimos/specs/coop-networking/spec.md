## ADDED Requirements

### Requirement: The same place on every peer
When the last crossing of a journey ends without the cutter's ram, with somebody aboard or swimming in from it still alive, the host SHALL set the run flag `donde:<place>:<scene>` before it sends the crossing's result, and only if no such flag is set: the first crossing to touch land decides, whichever raft comes later. The scene, 1 or 2, comes from the host's own count of that place, since each profile has another. So every peer that reads the ending ("Every peer reads the same ending") reads the same three pages, each in its own language, over the same picture; whoever joined or came back on that crossing too, because the flags reach them whole. A peer that does not know the place it is told SHALL read the ending with no place. The flag is not kept with a run that is put down. With exactly 1 player nothing is sent.

#### Scenario: Two languages, one lawn
- **GIVEN** a host in Spanish and a client in English whose raft touches land
- **WHEN** the summaries show
- **THEN** both stand on the golf course, the host reads "¿Y lo demás de qué color es?" and the client "And what color's the rest of it?"

#### Scenario: Two rafts
- **GIVEN** a party of three whose first two land on one raft while the third is still at sea on another
- **WHEN** the third lands and the ending plays
- **THEN** all three read the place of the first raft

#### Scenario: A raft that brings nobody
- **GIVEN** a party of three on two rafts, whose first raft reaches land with its two riders dead
- **WHEN** the third lands alive, later
- **THEN** the place is set by the third's raft, with its own landing

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** they land
- **THEN** the flag is set the same way and nothing goes out
