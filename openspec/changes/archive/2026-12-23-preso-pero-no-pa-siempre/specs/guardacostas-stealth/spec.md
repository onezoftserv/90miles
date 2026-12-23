## MODIFIED Requirements

### Requirement: Captives
A captured player SHALL be a captive: they cannot move, use, craft or pick up, but keep quick chat, and their meters run as usual. Their soldier leads them at walking pace to the dinghy, then returns to the search; a soldier leading a captive does not search. The captive sits in the dinghy until freed or taken. A captive or taken player SHALL NOT board a launch or a route, the last tide's included; only the stolen dinghy (escape-routes `chalupa`) takes its captives along, and frees them. A soldier never captures a downed or dropped body, and the touch count resets when contact breaks. With 1 player the first capture is a whole-party capture.

#### Scenario: Led to the dinghy
- **GIVEN** a host and a client, and a soldier that captures the client's player 12 tiles from the landing
- **WHEN** the soldier leads them away
- **THEN** both peers show the captive following the soldier to the dinghy, where they sit, and the soldier walks back to its search

#### Scenario: A captive cannot act
- **GIVEN** a client whose player is a captive
- **WHEN** the client sends move, use and pick-up intents
- **THEN** the host ignores them, and the client's quick chat still reaches every peer

#### Scenario: Breaking contact
- **GIVEN** a solo player whom a soldier has touched for 1.5 s
- **WHEN** the player runs out of reach and the soldier touches them again 3 s later
- **THEN** the player is captured only after a fresh 2 s of touch

#### Scenario: A teammate launches past the dinghy
- **GIVEN** a host and a client, the client's player sitting captive within boarding reach of the raft
- **WHEN** the host's player launches it
- **THEN** only the host's player leaves, and the captive is still in the dinghy for the squad

### Requirement: Taken captives
When the squad leaves with captives, or the cutter rams a vessel, while a free player is left, each captive SHALL be taken: out of play like a rider waiting on the next shore (hidden, unhurt, meters frozen), with every item gone except keepsakes, and with their secret items laid on the landing beach (for a rammed rider, the beach of the island they left). A taken captive has left the island for Split parties. They land with the party on the next island loaded and join a later whole-party capture. No landing SHALL leave a player captive. Solo never gets here: a lone rider rammed is a whole-party capture. (Changes docs/BESTIARY.md "Shore squad".)

#### Scenario: Taken, and back on the next island
- **GIVEN** a host and a client, the client's player taken with a knife, 2 rope and the Foto de la familia keepsake
- **WHEN** the host's player later crosses to the coast cay
- **THEN** both players land on the coast cay, and the client's player holds only the Foto

#### Scenario: The compass stays behind
- **GIVEN** a host and a client, the client's player sitting captive with the broken compass
- **WHEN** the squad leaves and takes them
- **THEN** the compass lies on the landing beach on the host, and every peer sees it there

#### Scenario: The island empties
- **GIVEN** a 2-player run whose first player waits on the coast cay's shore, and whose second player is taken on the sandbar
- **WHEN** the squad has left
- **THEN** the coast cay loads, and both players land on it

#### Scenario: Rammed while a teammate is ashore
- **GIVEN** a host and a client, the client's player rammed with rope and the broken compass while the host's player is on the island
- **WHEN** the host's player later crosses
- **THEN** no scene played at the ram, the compass was laid on the beach left behind, and the client's player lands on the next island free, without the rope
