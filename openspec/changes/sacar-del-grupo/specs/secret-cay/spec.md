## MODIFIED Requirements

### Requirement: A leaver's secret items
When a co-op player is removed from the run (a client that stayed disconnected), the host SHALL lay every secret item that player carried on the ground at the player's last position, so the secret never leaves the run with them. A player who had already left the island by a route is skipped: their items left with them, and what a disconnect at sea does belongs to the crossing work. From somebody the host puts out (coop-networking "What somebody put out was carrying") the pieces SHALL never be lost nor go over the side: on the island they lie at that player's feet, where there is ground under them; from anywhere else they go into the bag of one of those with them who can take their things, or else of whoever hosts, or of the first living player if the host is dead, however full and heavy it is, and what had to make room goes where the rest of the things go. With 1 player there is no client to remove, and death ends the run.

#### Scenario: A client leaves holding the compass
- **GIVEN** a host and a client whose player carries the broken compass at a known position
- **WHEN** the client disconnects and its player is removed after the downed time
- **THEN** the compass lies on the ground at that last position on the host, and any peer still in the run sees it there

#### Scenario: A rider who already left the island
- **GIVEN** a host and a client whose player carries the broken compass and has left the island by a route
- **WHEN** the client disconnects and its player is removed
- **THEN** no compass is laid on the island

#### Scenario: Put out at sea with the compass
- **GIVEN** Yuni alone on a raft with the broken compass, and the host on the island with every slot of their bag taken
- **WHEN** the host puts her out
- **THEN** the host has the compass, and one stack of theirs lies at their feet

#### Scenario: Exactly 1 player goes on with the hunt
- **GIVEN** a host left alone after putting out whoever carried the compass
- **WHEN** they go on with the hunt
- **THEN** both pieces can still be brought together in that run
