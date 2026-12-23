## MODIFIED Requirements

### Requirement: The big thing on every peer
The host alone SHALL decide who Felo's thing goes with and everything that happens to it. Ashore it travels as every heavy find does. At sea the crossing's play state SHALL carry which thing is aboard, who is using or holding it, what is left of its share, and when it was last tied, lost, thrown over, saluted, taken for a yacht, filled by a squall, a tier short or pecked by the galleguito, so every peer draws it and reads the same row; a client's malformed or unknown state changes nothing. Whether it is tied, whether the backdrop or the mattress is spent, and how many tiers the cake has left are run flags, which every peer has. A joiner, or a player who comes back, SHALL see it as it is. When a split party leaves one island on two crossings, only the raft that loaded it has it, on every screen. Whoever uses it and drops out lets go. With exactly 1 player offline nothing is sent.

#### Scenario: A client sits down
- **GIVEN** a host and a client on a raft with the chair
- **WHEN** the client holds at it for 4 s
- **THEN** both screens show the client in the chair, the client has 1 Ánimo more, and the host's hold there does nothing

#### Scenario: Somebody joins at sea
- **GIVEN** a raft with the mattress aboard, tied, after a squall
- **WHEN** a client joins the crossing
- **THEN** they see it on the deck, and it offers them nothing

#### Scenario: Two peers and one squall
- **GIVEN** a host and a client on a raft with the fridge aboard, tied down
- **WHEN** a squall hits
- **THEN** both rows say that the fridge filled with rain, and each player has two cups in their own bag

#### Scenario: Two rafts
- **GIVEN** a party of four that leaves island 2 on two rafts, the bust beside the first
- **WHEN** both are at sea
- **THEN** the bust is on the first raft's deck on every peer, and on the second's on none

#### Scenario: Solo sends nothing
- **GIVEN** exactly one offline player who ties the chair and sits in it
- **WHEN** the crossing ends
- **THEN** everything applied and nothing was sent to anyone
