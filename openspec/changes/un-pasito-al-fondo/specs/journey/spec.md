## MODIFIED Requirements

### Requirement: Somebody wants a lift
In a run whose forks have a small print ("The small print of a heading"), somebody SHALL wait for a lift at the arrow of one of islands 2, 3 and 4, each as likely; and when that is island 2 or island 4, somebody else SHALL wait at the other of those two, unless it is the island of the raft's something (below). So there are two in a run at most (data), never two alike, and whoever pays on a beach never shares it with the next one who asks. Each is one of the passengers the game has a file for, bound for one of the two islands offered there, each as likely. Where, who and where to SHALL come from the run's number alone, by dice of their own: who, by one roll each: at the arrow the dice picked, the highest who is not kept from its heading; at the other, the highest of those left who is not kept from that one, somebody passed over at the first included. So a passenger added to the game later takes a share and changes nobody else's deal, and everybody who plays that number finds the same ones. Nobody SHALL be dealt to the island where the number deals something for the raft ("Somebody has your raft" of `escape-routes`), to the secret cay, or to run number 0; and three are not dealt to a heading that would leave them with nothing to do or with too much: the man who knows and the inspector to one with `lancha`, whose sea has been swept before you, and the courier to one with `corriente`, where one paddles to the same side all the way. Where nobody is left who can go, nobody waits. A neighbour ("Neighbours at sea" of `crossing`) who is the same person as the one waiting on island 2 SHALL not come on the crossing that leaves it.

Dealing a passenger SHALL change no island, no print, no sea and nobody else of the run. Once a passenger has been landed they SHALL not wait again in that run, also when the party is sent back to an island before; one who was caught with the party SHALL be waiting again where they were. With exactly 1 player, offline, the same.

#### Scenario: Solo, how often
- **GIVEN** 20,000 run numbers
- **WHEN** each is asked
- **THEN** none without a small print deals a passenger, and each of the others deals one or two, never on the island of the raft's something; 53 to 59 of 100 of them deal two, always at islands 2 and 4 and never the same one; each of the six is in 22 to 30 of 100 of them; and nobody is bound for a heading they are kept from

#### Scenario: Solo, one more changes nobody
- **GIVEN** 20,000 run numbers and a seventh passenger's file added
- **WHEN** each is asked again
- **THEN** every number that does not deal the seventh deals whom it dealt before, at the same arrows and to the same islands

#### Scenario: Solo, everything else as it was
- **GIVEN** a run number that deals a passenger to island 2
- **WHEN** its islands, prints and seas are compared with the passengers held off
- **THEN** they are the same, piece by piece

#### Scenario: Solo, landed and sent back
- **GIVEN** one offline player who took the man with the pig from island 2 to island 3 and was caught on that beach
- **WHEN** island 2 begins again
- **THEN** nobody waits at its arrow

#### Scenario: Solo, caught together
- **GIVEN** one offline player caught with the groom aboard on the crossing out of island 3
- **WHEN** they begin island 2 again and come back to island 3
- **THEN** nobody waits at the arrow of island 2, and the groom waits at the arrow of island 3, bound for the same island

#### Scenario: Solo, one gets off and another gets on
- **GIVEN** one offline player who took the groom from island 2 to island 3, on a number that deals the exes to island 4
- **WHEN** they walk island 3 and then island 4
- **THEN** on island 3 there are the groom and his bride and nobody by the arrow, and on island 4 the exes wait by it

#### Scenario: Solo, the man in the tube
- **GIVEN** a number whose neighbour is the courier, due on the crossing that leaves island 2, and whose passenger on island 2 is the courier
- **WHEN** its one player leaves island 2 by the other heading
- **THEN** nobody comes alongside in a tube
