## ADDED Requirements

### Requirement: A vessel laid whole by a set piece
A set piece's `LAY_VESSEL` effect SHALL lay the vessel its recipe names at the island's build site for that recipe when that site is unbuilt: the deposits in it lie back on the sand on its land side, it completes as at the end of its work (it becomes the vessel on every peer, joiners included), and the vessel gets the fitting the effect names with its integrity at its new maximum. When the island already has that vessel built or beached, or has no such site, the recipe's own inputs and the fitting's SHALL lie at the set piece instead. Every player on the island reads which. The vessel is launched as any built raft. One player offline: the same.

#### Scenario: A raftless arrival gets the raft
- **GIVEN** a solo run that reached the village by Ramón's boat, its raft site holding 2 driftwood deposited
- **WHEN** a set piece lays the raft with the padding
- **THEN** a raft at 115 of 115 with the padding lies at the site, the 2 driftwood lie on the sand beside it, and the player can launch it

#### Scenario: A raft already on the shore
- **GIVEN** a solo run whose raft lies beached at the village at 60 of 100
- **WHEN** a set piece lays the raft with the padding
- **THEN** the beached raft is unchanged and 6 driftwood, 3 inner tubes and 4 rope lie at the set piece
